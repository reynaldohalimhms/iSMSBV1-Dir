SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

--use SMSIndonesia_BTM_WMS_UAT
--declare @batchid uniqueidentifier = 'F632C8F5-597E-4DDB-9A6C-A7842AD82586'  
DECLARE @batchid UNIQUEIDENTIFIER --= '$(BatchId)'
DECLARE @result NVARCHAR(500)
declare @areacode nvarchar(10) = '$(AreaCode)'

DECLARE curbatchid CURSOR STATIC
FOR
SELECT DISTINCT batchid
FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundCreditNote
WHERE AreaCode = @areacode
	AND Ayostatus IN (
		'cancelled'
		,'pesanan-dibatalkan'
		)
	and Status = 'V' and convert(date,createddate) >= convert(date,getdate()-7)

OPEN curbatchid

FETCH NEXT FROM curbatchid INTO @batchid

WHILE @@fetch_status = 0
BEGIN
	RETRY:
	BEGIN TRANSACTION
	BEGIN TRY

		IF OBJECT_ID('tempdb..#tempPO') IS NOT NULL
			DROP TABLE #tempPO

		SELECT DISTINCT *
		INTO #tempPO
		FROM ismsintdb_id.dbo.AYO2ISMSInboundCreditNote
		WHERE right(rtrim(areacode), 3) = (
				SELECT right(rtrim(SiteInfoDDMSiteDescription), 3)
				FROM siteinfo
				)
			AND batchid = @batchid
			AND ayostatus IN (
				'cancelled'
				,'pesanan-dibatalkan'
				)

		DECLARE @creditnoteid UNIQUEIDENTIFIER
			,@purchaseorderid UNIQUEIDENTIFIER
			,@customerid UNIQUEIDENTIFIER
			,@CreditNoteNetAmountDocCur DECIMAL

		SELECT @creditnoteid = CreditNote.Creditnoteid
			,@purchaseorderid = PurchaseOrder.PurchaseOrderId
			,@customerid = purchaseorder.PurchaseOrderOrder_CustomerId
			,@CreditNoteNetAmountDocCur = creditnote.CreditNoteNetAmountDocCur
		FROM [#tempPO]
		INNER JOIN CreditNote ON creditnote.Creditnotecode = [#tempPO].Creditnotecode
		INNER JOIN PurchaseOrder ON CreditNote.CreditNote_PurchaseOrderId = PurchaseOrder.PurchaseOrderId

		DECLARE @currDDMSite UNIQUEIDENTIFIER = (
				SELECT SiteInfo_DDMSiteId
				FROM SiteInfo
				)
		DECLARE @currDDMBatch INT = (
				SELECT SiteInfoDDMBatch
				FROM SiteInfo
				)

		UPDATE creditnote
		SET creditnoteoutstandingamountdoccur = creditnotenetamountdoccur
			,creditnotestatus = 'X'
			,creditnote_cancellationreasonid = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			,CreditNoteModDate = getdate()
			,CreditNoteDDMBatch = (
				SELECT SiteInfoDDMBatch
				FROM siteinfo
				)
			,CreditNoteModUserid = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
		WHERE creditnoteid = @creditnoteid

		--CANCEL PO
		UPDATE purchaseorder
		SET purchaseorderstatus = 'X'
			,purchaseorder_cancellationreasonid = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			,PurchaseOrderModDate = getdate()
			,PurchaseOrderDDMBatch = (
				SELECT SiteInfoDDMBatch
				FROM siteinfo
				)
			,PurchaseOrderModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
		WHERE purchaseorderid = @purchaseOrderId

		--WRITE CN LOG
		INSERT INTO creditnotestatuslog (
			creditnotestatuslogid
			,creditnotestatuslogstatus
			,creditnotestatuslog_creditnoteid
			,creditnotestatuslogmoduserid
			,creditnotestatuslogmoddate
			,creditnotestatuslogddmsiteid
			,creditnotestatuslogddmbatch
			)
		VALUES (
			Newid()
			,'X'
			,@creditnoteid
			,'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			,Getdate()
			,@currDDMSite
			,@currDDMBatch
			)

		--WRITE PO LOG
		INSERT INTO purchaseorderstatuslog (
			purchaseorderstatuslogid
			,purchaseorderstatuslogstatus
			,purchaseorderstatuslog_purchaseorderid
			,purchaseorderstatuslogmoduserid
			,purchaseorderstatuslogmoddate
			,purchaseorderstatuslogddmsiteid
			,purchaseorderstatuslogddmbatch
			)
		VALUES (
			Newid()
			,'X'
			,@purchaseorderid
			,'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			,Getdate()
			,@currDDMSite
			,@currDDMBatch
			)

		UPDATE invoice
		SET invoiceoutstandingamountdoccur = @CreditNoteNetAmountDocCur
			,InvoiceModDate = GETDATE()
		WHERE invoiceid IN (
				SELECT creditnoteinvoice_invoiceid
				FROM creditnoteinvoice WITH (NOLOCK)
				WHERE creditnoteinvoice_creditnoteid = @creditnoteid
				)

		--Cancel movement		
		UPDATE movement
		SET movementstatus = 'R'
			,MovementModDate = getdate()
			,movementModUserid = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			,Movement_CancellationReasonId = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
		FROM dbo.Movement
		WHERE Movement_PurchaseOrderId = @purchaseorderid

		INSERT MovementStatusLog (
			MovementStatusLogId
			,MovementStatusLog_MovementId
			,MovementStatusLogStatus
			,MovementStatusLogModUserId
			,MovementStatusLogModDate
			,MovementStatusLogDDMSiteId
			,MovementStatusLogDDMBatch
			)
		SELECT newid()
			,movementid
			,'R'
			,'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			,getdate()
			,MovementDDMSiteId
			,MovementDDMBatch
		FROM dbo.Movement
		WHERE Movement_PurchaseOrderId = @purchaseorderid

		--unallocate 
		UPDATE invoice
		SET InvoiceOutStandingAmountDocCur = InvoiceOutStandingAmountDocCur + CreditNoteInvoiceAmountDocCur
		FROM CreditNoteInvoice
		INNER JOIN Invoice ON CreditNoteInvoice.CreditNoteInvoice_InvoiceId = Invoice.InvoiceId
		WHERE (CreditNoteInvoice.CreditNoteInvoice_CreditNoteId = @creditnoteid)

		DELETE creditnoteinvoice
		WHERE creditnoteinvoice_creditnoteid = @creditnoteid

		--cancel visit activity
		UPDATE visitactivity
		SET visitactivitystatus = 'C'
			,VisitActivityModDate = getdate()
			,VisitActivityModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
		WHERE VisitActivityEntityId = @purchaseorderid

		BEGIN --[CLEANUP]
			UPDATE customer
			SET CustomerAvailableCreditNote = CustomerAvailableCreditNote + @CreditNoteNetAmountDocCur
			WHERE customerid = @customerid

			UPDATE AYO2ISMSInboundCreditNote
			SET STATUS = 'S'
				,modifieddate = getdate()
			FROM ismsintdb_id.dbo.AYO2ISMSInboundCreditNote
			WHERE right(rtrim(areacode), 3) = (
					SELECT right(rtrim(SiteInfoDDMSiteDescription), 3)
					FROM siteinfo
					)
				AND batchid = @batchid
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
			,'[AYOtoISMS_Order_LoadPOCancel]'
			,'I'
			,'receipt creation process completed'
			,getdate()
			)

		COMMIT TRANSACTION

	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		IF ERROR_NUMBER() = 1205
		BEGIN
			WAITFOR DELAY '00:00:00.05'
			GOTO RETRY
		END

		SET @result = 'Execution error on [AYOtoISMS_Order_LoadPOCancel] Line ' + CAST(ERROR_LINE() AS VARCHAR(50)) + ' : ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()
		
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
			,'[AYOtoISMS_Order_LoadPOCancel]'
			,'E'
			,@result
			,getdate()
			)


	END CATCH

	FETCH NEXT FROM curbatchid INTO @batchid
END

CLOSE curbatchid
DEALLOCATE curbatchid

	


