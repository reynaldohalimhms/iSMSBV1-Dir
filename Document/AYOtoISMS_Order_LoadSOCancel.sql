SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

--DECLARE @batchid UNIQUEIDENTIFIER = '$(BatchId)'
--use SMSIndonesia_BTM_WMS_UAT
--declare @batchid uniqueidentifier = 'F632C8F5-597E-4DDB-9A6C-A7842AD82586'
declare @areacode nvarchar(10) = '$(AreaCode)'
DECLARE @batchid UNIQUEIDENTIFIER
DECLARE @result NVARCHAR(500)
DECLARE @invoiceid UNIQUEIDENTIFIER
	,@salesorderid UNIQUEIDENTIFIER
	,@movementid UNIQUEIDENTIFIER
	,@customerid UNIQUEIDENTIFIER


DECLARE curbatchid CURSOR STATIC
FOR
SELECT DISTINCT batchid
FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundInvoice
WHERE AreaCode = @areacode
	AND Ayostatus IN (
		'cancelled'
		,'pesanan-dibatalkan'
		)
and Status <> 'S' and AyoStatus IN ('cancelled','pesanan-dibatalkan') and convert(date,createddate) >= convert(date,getdate()-7)

OPEN curbatchid

FETCH NEXT FROM curbatchid INTO @batchid

WHILE @@fetch_status = 0
BEGIN
	RETRY:
	BEGIN TRY
		BEGIN TRANSACTION

		IF OBJECT_ID('tempdb..#tempSO') IS NOT NULL
			DROP TABLE #tempSO

		SELECT DISTINCT *
		INTO #tempSO
		FROM ismsintdb_id.dbo.AYO2ISMSInboundInvoice
		WHERE right(rtrim(areacode), 3) = (
				SELECT right(rtrim(SiteInfoDDMSiteDescription), 3)
				FROM siteinfo
				)
			AND batchid = @batchid

		SELECT TOP 1 @invoiceid = Invoice.InvoiceId
			,@salesorderid = SalesOrder.SalesOrderId
			,@movementid = Movement.MovementId
			,@customerid = SalesOrder.SalesOrder_CustomerId
		FROM SalesOrder
		LEFT JOIN Movement ON SalesOrder.SalesOrderId = Movement.Movement_SalesOrderId
		RIGHT JOIN Invoice ON SalesOrder.SalesOrderId = Invoice.Invoice_SalesOrderId
		RIGHT JOIN [#tempSO] ON Invoice.InvoiceCode = [#tempSO].InvoiceCode

		DECLARE @currDDMSite UNIQUEIDENTIFIER = (
				SELECT SiteInfo_DDMSiteId
				FROM SiteInfo
				)
		DECLARE @currDDMBatch INT = (
				SELECT SiteInfoDDMBatch
				FROM SiteInfo
				)

		--cancel Invoice
		UPDATE invoice
		SET Invoicestatus = 'X'
			,InvoiceDDMBatch = @currDDMBatch
			,InvoiceModDate = getdate()
			,invoiceModUserID = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			,Invoice_CancellationReasonId = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
		WHERE InvoiceID = @invoiceid

		INSERT INTO invoicestatuslog (
			InvoiceStatusLogId
			,InvoiceStatusLogStatus
			,InvoiceStatusLog_InvoiceId
			,InvoiceStatusLog_GroupInvoiceId
			,InvoiceStatusLogModUserId
			,InvoiceStatusLogModDate
			,InvoiceStatusLogDDMSiteId
			,InvoiceStatusLogDDMBatch
			)
		SELECT newid() AS InvoiceStatusLogId
			,'X' AS InvoiceStatusLogStatus
			,@invoiceid AS InvoiceStatusLog_InvoiceId
			,NULL AS InvoiceStatusLog_GroupInvoiceId
			,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS InvoiceStatusLogModUserId
			,getdate() AS InvoiceStatusLogModDate
			,@currDDMSite AS InvoiceStatusLogDDMSiteId
			,@currDDMBatch AS InvoiceStatusLogDDMBatch

		IF @movementid IS NOT NULL
		BEGIN
			--cancel movement
			UPDATE movement
			SET MovementStatus = 'R'
				,MovementDDMBatch = @currDDMBatch
				,MovementModDate = getdate()
				,MovementModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
				,Movement_CancellationReasonId = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			WHERE MovementId = @movementid

			INSERT INTO MovementStatusLog (
				MovementStatusLogId
				,MovementStatusLog_MovementId
				,MovementStatusLogStatus
				,MovementStatusLogModUserId
				,MovementStatusLogModDate
				,MovementStatusLogDDMSiteId
				,MovementStatusLogDDMBatch
				)
			SELECT newid() AS MovementStatusLogId
				,@movementid AS MovementStatusLog_MovementId
				,'R' AS MovementStatusLogStatus
				,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementStatusLogModUserId
				,getdate() AS MovementStatusLogModDate
				,@currDDMSite AS MovementStatusLogDDMSiteId
				,@currDDMBatch AS MovementStatusLogDDMBatch
		END

		--cancel SO
		UPDATE customer
		SET customer.CustomerTotalConfirmedSalesOrder = customer.CustomerTotalConfirmedSalesOrder - SalesOrder.SalesOrderNetAmountDocCur
		FROM customer
		INNER JOIN salesorder ON customer.customerid = salesorder.SalesOrderDelivery_CustomerId
		WHERE salesorder.salesorderid = @salesorderid
			AND salesorder.salesorderstatus IN ('C','S')

		UPDATE salesorder
		SET SalesOrderStatus = 'X'
			,SalesOrderDDMBatch = @currDDMBatch
			,SalesOrderModDate = getdate()
			,SalesOrderModUserID = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			,SalesOrder_CancellationReasonId = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
		WHERE SalesOrderId = @salesorderid

		INSERT INTO SalesOrderStatusLog (
			SalesOrderStatusLogId
			,SalesOrderStatusLogStatus
			,SalesOrderStatusLog_SalesOrderId
			,SalesOrderStatusLogModUserId
			,SalesOrderStatusLogModDate
			,SalesOrderStatusLogDDMSiteId
			,SalesOrderStatusLogDDMBatch
			)
		SELECT newid() AS SalesOrderStatusLogId
			,'X' AS SalesOrderStatusLogStatus
			,@salesorderid AS SalesOrderStatusLog_SalesOrderId
			,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderStatusLogModUserId
			,getdate() AS SalesOrderStatusLogModDate
			,@currDDMSite AS SalesOrderStatusLogDDMSiteId
			,@currDDMBatch AS SalesOrderStatusLogDDMBatch

		--cancel visit activity
		UPDATE visitactivity
		SET visitactivitystatus = 'C'
			,VisitActivityModDate = getdate()
			,VisitActivityModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
		WHERE VisitActivityEntityId = @salesorderid

		BEGIN --[CLEANUP]
			UPDATE AYO2ISMSInboundInvoice
			SET STATUS = 'S'
				,modifieddate = getdate()
			FROM ismsintdb_id.dbo.AYO2ISMSInboundInvoice
			WHERE right(rtrim(areacode), 3) = (
					SELECT right(rtrim(SiteInfoDDMSiteDescription), 3)
					FROM siteinfo
					)
				AND batchid = @batchid

			-- by Aam, to update status AYO2ISMSInboundRaw 
			UPDATE ismsintdb_id.dbo.AYO2ISMSInboundRaw
			SET STATUS = 'S'
			WHERE batchid = @batchid
				--			 drop  
				--  table #tempCreditNoteCode
				--drop 
				--  table #tempPO 
		END --[CLEANUP]

		INSERT INTO ISMSINTDB_ID.dbo.AYO2ISMSInboundLogs (
			batchid
			,filename
			,ModuleName
			,escalation
			,TEXT
			,DATETIME
			)
		VALUES (
			@batchid
			,''
			,'[AYOtoISMS_Order_LoadSOCancel]'
			,'I'
			,'SO cancellation process completed'
			,getdate()
			)
		
		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		IF ERROR_NUMBER() = 1205
		BEGIN
			WAITFOR DELAY '00:00:01'
			GOTO RETRY
		END

		SET @result = 'Execution error on [AYOtoISMS_Order_LoadSOCancel] line ' + CAST(ERROR_LINE() AS VARCHAR(50)) + ' : ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()

		INSERT INTO ISMSINTDB_ID.dbo.AYO2ISMSInboundLogs (
			batchid
			,filename
			,ModuleName
			,escalation
			,TEXT
			,DATETIME
			)
		VALUES (
			@batchid
			,''
			,'[AYOtoISMS_Order_LoadSOCancel]'
			,'E'
			,@result
			,getdate()
			)
	END CATCH
	
	FETCH NEXT FROM curbatchid INTO @batchid
END

CLOSE curbatchid
DEALLOCATE curbatchid


