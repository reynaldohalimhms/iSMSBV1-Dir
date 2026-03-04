SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

DECLARE @batchid UNIQUEIDENTIFIER = '$(BatchId)'
--use SMSIndonesia_MKW_PRD_UAT
--declare @batchid uniqueidentifier = '00E3901F-837E-4E2A-B294-B1E1497D39DF'
DECLARE @result NVARCHAR(500)
DECLARE @lineid UNIQUEIDENTIFIER

CREATE TABLE #tempCN (
	creditnotecode NVARCHAR(24)
	,ProductReturnID NVARCHAR(50)
	)

CREATE TABLE #tempINV (
	invoicecode NVARCHAR(24)
	,ProductReturnID NVARCHAR(50)
	,id NVARCHAR(50)
	,Productreturnamountallocated DECIMAL
	)

CREATE TABLE #tempRCP (
	receiptcode NVARCHAR(24)
	,id NVARCHAR(50)
	,paymentamount DECIMAL
	)

DECLARE @currDDMSite UNIQUEIDENTIFIER = (
		SELECT SiteInfo_DDMSiteId
		FROM SiteInfo
		)
	,@currDDMBatch INT = (
		SELECT SiteInfoDDMBatch
		FROM SiteInfo
		)

RETRY:
BEGIN TRANSACTION
BEGIN TRY

	INSERT INTO #tempINV
	SELECT DISTINCT invoicecode
		,ProductReturnID
		,id
		,isnull(Productreturnamountallocated, 0) AS Productreturnamountallocated
	FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundInvoice
	WHERE batchid = @batchid
		AND AyoStatus = 'diproses'
		AND invoicecode IS NOT NULL

	INSERT INTO #tempCN
	SELECT DISTINCT creditnotecode
		,ProductReturnID
	FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundCreditnote
	WHERE batchid = @batchid
		AND AyoStatus = 'created'
		AND creditnotecode IS NOT NULL

	INSERT INTO #tempRCP
	SELECT DISTINCT receiptcode
		,id
		,isnull(paymentamount, 0) paymentamount
	FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundPayment
	WHERE batchid = @batchid
		AND AyoStatus = 'diproses'
		AND receiptcode IS NOT NULL AND ISNULL([Payment Reference],'') <> 'ayo collection'

	BEGIN --[Insert CNI]
		SELECT invoicecode
			,#tempINV.ProductReturnID
			,id
			,Productreturnamountallocated
			,creditnotecode
		INTO #CNI
		FROM #tempINV
		INNER JOIN #tempCN ON #tempCN.ProductReturnID = #tempINV.ProductReturnID

		INSERT INTO creditnoteinvoice (
			CreditNoteInvoiceId
			,CreditNoteInvoice_CreditNoteId
			,CreditNoteInvoice_InvoiceId
			,CreditNoteInvoiceAmountDocCur
			,CreditNoteInvoiceAllocationAmountBasCur
			,CreditNoteInvoiceAllocationAmountSbsCur
			,CreditNoteInvoiceModUserId
			,CreditNoteInvoiceModDate
			,CreditNoteInvoiceDDMSiteId
			,CreditNoteInvoiceDDMBatch
			)
		SELECT newid() CreditNoteInvoiceId
			,creditnote.creditnoteid AS CreditNoteInvoice_CreditNoteId
			,invoice.invoiceid AS CreditNoteInvoice_InvoiceId
			,Productreturnamountallocated CreditNoteInvoiceAmountDocCur
			,Productreturnamountallocated AS CreditNoteInvoiceAllocationAmountBasCur
			,Productreturnamountallocated AS CreditNoteInvoiceAllocationAmountSbsCur
			,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS CreditNoteInvoiceModUserId
			,getdate() AS CreditNoteInvoiceModDate
			,@currDDMSite AS CreditNoteInvoiceDDMSiteId
			,@currDDMBatch AS CreditNoteInvoiceDDMBatch
		FROM creditnote
		INNER JOIN #CNI ON #CNI.creditnoteCode = Creditnote.Creditnotecode
		INNER JOIN invoice ON invoice.invoicecode = #CNI.invoicecode

		UPDATE creditnote
		SET CreditNoteOutStandingAmountDocCur = CreditNoteOutStandingAmountDocCur - Productreturnamountallocated
			,creditnotemoddate = getdate()
		FROM creditnote
		INNER JOIN (
			SELECT sum(Productreturnamountallocated) Productreturnamountallocated
				,creditnotecode
			FROM #CNI
			GROUP BY creditnotecode
			) CNI ON creditnote.creditnotecode = CNI.creditnotecode
	END --[Insert CNI]

	BEGIN --[Insert RCI]
		SELECT receiptcode
			,#tempINV.id
			,invoicecode
			,paymentamount
			,Productreturnamountallocated
		INTO #RCI
		FROM #tempRCP
		INNER JOIN #tempINV ON #tempRCP.id = #tempINV.id

		INSERT INTO receiptinvoice (
			ReceiptInvoiceId
			,ReceiptInvoice_ReceiptId
			,ReceiptInvoice_InvoiceId
			,ReceiptInvoiceInvoiceAmountDocCur
			,ReceiptInvoiceAllocationAmountBasCur
			,ReceiptInvoiceAllocationAmountSbsCur
			,ReceiptInvoicePosted
			,ReceiptInvoiceModUserId
			,ReceiptInvoiceModDate
			,ReceiptInvoiceDDMSiteId
			,ReceiptInvoiceDDMBatch
			)
		SELECT newid() AS ReceiptInvoiceId
			,receipt.receiptid AS ReceiptInvoice_ReceiptId
			,invoice.invoiceid AS ReceiptInvoice_InvoiceId
			,paymentamount AS ReceiptInvoiceInvoiceAmountDocCur
			,paymentamount AS ReceiptInvoiceAllocationAmountBasCur
			,paymentamount AS ReceiptInvoiceAllocationAmountSbsCur
			,1 AS ReceiptInvoicePosted
			,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS ReceiptInvoiceModUserId
			,getdate() ReceiptInvoiceModDate
			,@currDDMSite AS ReceiptInvoiceDDMSiteId
			,@currDDMBatch AS ReceiptInvoiceDDMBatch
		FROM invoice
		INNER JOIN #RCI ON invoice.invoicecode = #RCI.invoicecode
		INNER JOIN receipt ON receipt.receiptcode = #RCI.receiptcode

		UPDATE receipt
		SET ReceiptOutstandingAmountDocCur = ReceiptOutstandingAmountDocCur - paymentamount
			,receiptmoddate = getdate()
		FROM receipt
		INNER JOIN #RCI ON receipt.receiptcode = #RCI.receiptcode
	END --[Insert RCI]

	UPDATE invoice
	SET InvoiceOutStandingAmountDocCur = InvoiceOutStandingAmountDocCur - (paymentamount + Productreturnamountallocated)
		,invoicemoddate = getdate()
	FROM invoice
	INNER JOIN #RCI ON invoice.invoicecode = #RCI.invoicecode

	UPDATE customer
	SET CustomerAvailableCashLimit = CASE 
			WHEN PaymentFormIsUpdateCashLimit = 1
				AND paymentformiscredit = 0
				THEN CustomerAvailableCashLimit - ReceiptAmountDocCur
			ELSE CustomerAvailableCashLimit
			END
		,CustomerAvailableCreditLimit = CASE 
			WHEN PaymentFormIsUpdateCashLimit = 0
				AND paymentformiscredit = 1
				THEN CustomerAvailableCreditLimit - ReceiptAmountDocCur
			ELSE CustomerAvailableCreditLimit
			END
	FROM receipt
	INNER JOIN paymentform ON receipt.Receipt_PaymentFormId = paymentform.paymentformid
	INNER JOIN customer ON receipt.Receipt_CustomerId = customer.customerid
	INNER JOIN #RCI ON #RCI.receiptcode = receipt.receiptcode 
	inner join invoice on #RCI.invoicecode = invoice.invoicecode
	WHERE PaymentFormVisibilityTo IS NULL and invoice.invoicestatus = 'I'

	UPDATE ISMSINTDB_ID.dbo.AYO2ISMSInboundInvoice
	SET STATUS = 'S'
		,modifieddate = getdate()
	WHERE batchid = @batchid
		AND AyoStatus = 'diproses'
		AND STATUS = 'V'
		AND invoicecode IS NOT NULL

	UPDATE ISMSINTDB_ID.dbo.AYO2ISMSInboundCreditnote
	SET STATUS = 'S'
		,modifieddate = getdate()
	WHERE batchid = @batchid
		AND AyoStatus = 'created'
		AND STATUS = 'V'
		AND creditnotecode IS NOT NULL

	UPDATE ISMSINTDB_ID.dbo.AYO2ISMSInboundPayment
	SET STATUS = 'S'
		,modifieddate = getdate()
	WHERE batchid = @batchid
		AND AyoStatus = 'diproses'
		AND STATUS = 'V'
		AND receiptcode IS NOT NULL

	UPDATE ISMSINTDB_ID.dbo.AYO2ISMSInboundRaw
	SET STATUS = 'S'
	WHERE batchid = @batchid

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
		,'[AYOtoISMS_Order_Assign]'
		,'I'
		,'order assign process completed'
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

	SET @result = 'Execution error on [AYOtoISMS_Order_Assign] line ' + CAST(ERROR_LINE() AS VARCHAR(50)) + ' : ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()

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
		,'[AYOtoISMS_Order_Assign]'
		,'E'
		,@result
		,getdate()
		)


END CATCH
