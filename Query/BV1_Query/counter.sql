DECLARE @filename varchar(40) = 'AAA'
DECLARE @start_job datetime = getdate()
DECLARE @ErrorLogCounter TABLE (
    [file_name] [varchar](40),
    exec_start datetime,
    exec_end datetime,
    msg varchar(max)
);
DECLARE @ErrorMessage NVARCHAR(4000);
DECLARE @ErrorSeverity INT;
DECLARE @ErrorState INT;
DECLARE @ErrorLine INT;

DECLARE @so_number_master int
DECLARE @so_number_trans int
DECLARE @invoice_number_master int
DECLARE @invoice_number_trans int
DECLARE @receipt_number_master int
DECLARE @receipt_number_trans int
DECLARE @po_number_master int
DECLARE @po_number_trans int
DECLARE @po_number_creditnote_master int
DECLARE @po_number_creditnote_trans int
SET NOCOUNT ON;

BEGIN TRY --UPDATE counter
BEGIN TRANSACTION;
	-- UPDATE MASTER COUNTER
	SELECT @po_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'PURCHASEORDER'
	SELECT @po_number_trans=RIGHT(MAX(purchaseordercode),7) from PurchaseOrder WITH (ROWLOCK)
	IF(@po_number_trans > @po_number_master)
	BEGIN
		PRINT concat('UPDATE PO COUNTER:',@po_number_master,'-->',@po_number_trans);
		UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@po_number_trans WHERE CodeNumberCounterCode = 'PURCHASEORDER'
	END

	SELECT @po_number_creditnote_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'CREDITNOTE'
	SELECT @po_number_creditnote_trans=RIGHT(MAX(creditnotecode),7) from CREDITNOTE WITH (ROWLOCK)
	IF(@po_number_creditnote_trans > @po_number_creditnote_master)
	BEGIN
		PRINT concat('UPDATE PO CREDIT NOTE COUNTER:',@po_number_creditnote_master,'-->',@po_number_creditnote_trans);
		UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@po_number_creditnote_trans WHERE CodeNumberCounterCode = 'CREDITNOTE'
	END
	
	SELECT @so_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'SALESORDER'
	SELECT @so_number_trans=RIGHT(MAX(salesordercode),7) from SalesOrder WITH (ROWLOCK)
	IF(@so_number_trans > @so_number_master)
	BEGIN
		PRINT concat('UPDATE SO COUNTER:',@so_number_master,'-->',@so_number_trans);
		UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@so_number_trans WHERE CodeNumberCounterCode = 'SALESORDER'
	END
	
	
	SELECT @invoice_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'INVOICE'
	SELECT @invoice_number_trans=RIGHT(MAX(invoicecode),7) from Invoice WITH (ROWLOCK)
	IF(@invoice_number_trans > @invoice_number_master)
	BEGIN
		PRINT concat('UPDATE INVOICE COUNTER:',@invoice_number_master,'-->',@invoice_number_trans);
		UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@invoice_number_trans WHERE CodeNumberCounterCode = 'INVOICE'
	END
	 
	SELECT @receipt_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'RECEIPT'
	SELECT @receipt_number_trans=RIGHT(MAX(receiptcode),7) from Receipt WITH (ROWLOCK)
	IF(@receipt_number_trans > @receipt_number_master)
	BEGIN
		PRINT concat('UPDATE RECEIPT COUNTER:',@receipt_number_master,'-->',@receipt_number_trans);
		UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@receipt_number_trans WHERE CodeNumberCounterCode = 'RECEIPT'
	END
	PRINT 'UPDATE DONE'
COMMIT TRANSACTION;	
END TRY
BEGIN
	CATCH
    
	SET @ErrorMessage = ERROR_MESSAGE();
	SET @ErrorSeverity = ERROR_SEVERITY();
	SET @ErrorState = ERROR_STATE();
	SET @ErrorLine = ERROR_LINE();
	insert into	@ErrorLogCounter([file_name],exec_start,exec_end,msg) values(@filename,@start_job,GETDATE(),@ErrorMessage);

	IF @@TRANCOUNT > 0
	BEGIN
		PRINT 'ROLLBACK TRANSACTION'
		print @ErrorMessage
		ROLLBACK TRANSACTION;
	END;
END CATCH;