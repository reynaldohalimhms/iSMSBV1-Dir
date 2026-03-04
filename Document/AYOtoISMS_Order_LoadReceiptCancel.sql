--declare @lineid uniqueidentifier= '1A85C784-2C1E-44EB-BDBC-C2A602C36331'
--use SMSIndonesia_BES_PRD_UAT
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

--DECLARE @batchid UNIQUEIDENTIFIER = '$(BatchId)'
declare @areacode nvarchar(10) = '$(AreaCode)'
DECLARE @batchid UNIQUEIDENTIFIER --= '1A85C784-2C1E-44EB-BDBC-C2A602C36331'
DECLARE @result NVARCHAR(500)

DECLARE cur CURSOR STATIC FOR
select distinct batchid 
from ISMSINTDB_ID.dbo.AYO2ISMSInboundPayment
where Status <> 'S' and AyoStatus IN ('cancelled','pesanan-dibatalkan')
and areacode = @areacode and convert(date,createddate) >= convert(date,getdate()-7)

open cur

fetch next from cur into @batchid
WHILE @@FETCH_STATUS = 0
BEGIN		
	RETRY:
	BEGIN TRANSACTION
	BEGIN TRY		
		IF OBJECT_ID('tempdb..#tempReceipt') IS NOT NULL DROP TABLE [#tempReceipt]

		SELECT DISTINCT batchid			
			,id
			,ReceiptCode
			,[ISMS Code]
			,AreaCode
			,PaymentAmount
			,payment_method
			,[Payment Reference]
			,invoice_number
			,AyoStatus
			,STATUS
			,createddate
			,modifieddate
			,created_at
		INTO [#tempReceipt]
		FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundPayment
		WHERE (
				RIGHT(RTRIM(AYO2ISMSInboundPayment.AreaCode), 3) = (
					SELECT RIGHT(RTRIM(SiteInfoDDMSiteDescription), 3) AS Expr1
					FROM SiteInfo
					)
				)
			AND (AYO2ISMSInboundPayment.STATUS <> 'S')
			AND (AYO2ISMSInboundPayment.batchid = @batchid)
			AND AyoStatus IN (
				'cancelled'
				,'pesanan-dibatalkan'
				)

		IF (@@ROWCOUNT) > 0
		BEGIN --[Cancel Receipt]
			DECLARE @currDDMBatch INT = (
					SELECT SiteInfoDDMBatch
					FROM SiteInfo
					)

			UPDATE receipt
			SET receiptstate = 'X'
				,receiptmoddate = getdate()
				,ReceiptDDMBatch = @currDDMBatch
				,receiptmoduserID = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
				,receipt_cancellationreasonid = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			FROM receipt
			INNER JOIN [#tempReceipt] ON receipt.receiptcode = [#tempReceipt].ReceiptCode

			--unallocate 
			UPDATE invoice
			SET InvoiceOutStandingAmountDocCur = InvoiceOutStandingAmountDocCur + ReceiptInvoiceInvoiceAmountDocCur
			FROM Receipt
			INNER JOIN ReceiptInvoice ON Receipt.ReceiptId = ReceiptInvoice.ReceiptInvoice_ReceiptId
			INNER JOIN Invoice ON ReceiptInvoice.ReceiptInvoice_InvoiceId = Invoice.InvoiceId
			INNER JOIN [#tempReceipt] ON receipt.receiptcode = [#tempReceipt].ReceiptCode

			DELETE receiptinvoice
			WHERE ReceiptInvoice_ReceiptId IN (
					SELECT receiptid
					FROM receipt
					INNER JOIN [#tempReceipt] ON receipt.receiptcode = [#tempReceipt].ReceiptCode
					)

			UPDATE customer
			SET CustomerAvailableCashLimit = CASE 
					WHEN PaymentFormIsUpdateCashLimit = 1
						AND paymentformiscredit = 0
						THEN CustomerAvailableCashLimit + ReceiptAmountDocCur
					ELSE CustomerAvailableCashLimit
					END
				,CustomerAvailableCreditLimit = CASE 
					WHEN PaymentFormIsUpdateCashLimit = 0
						AND paymentformiscredit = 1
						THEN CustomerAvailableCreditLimit + ReceiptAmountDocCur
					ELSE CustomerAvailableCreditLimit
					END
			FROM receipt
			INNER JOIN paymentform ON receipt.Receipt_PaymentFormId = paymentform.paymentformid
			INNER JOIN customer ON receipt.Receipt_CustomerId = customer.customerid
			INNER JOIN [#tempReceipt] ON receipt.receiptcode = [#tempReceipt].ReceiptCode
			WHERE PaymentFormVisibilityTo IS NULL

			UPDATE ismsintdb_id.dbo.AYO2ISMSInboundPayment
			SET STATUS = 'S'
			WHERE right(rtrim(areacode), 3) = (
					SELECT right(rtrim(SiteInfoDDMSiteDescription), 3)
					FROM siteinfo
					)
				AND batchid = @batchid

			-- by Aam, to update status AYO2ISMSInboundRaw 
			UPDATE ismsintdb_id.dbo.AYO2ISMSInboundRaw
			SET STATUS = 'S'
			WHERE batchid = @batchid
		END --[Cancel Receipt] 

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
			,'[AYOtoISMS_Order_LoadReceiptCancel]'
			,'I'
			,'receipt cancellation process completed'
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

		SET @result = 'Execution error : ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()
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
			,'[AYOtoISMS_Order_LoadReceiptCancel]'
			,'E'
			,@result
			,getdate()
			)
	END CATCH
		
	fetch next from cur into @batchid
END

close cur
deallocate cur



