DECLARE @query_tmp1 VARCHAR(MAX);
DECLARE @query_tmp2 VARCHAR(MAX);
DECLARE @query_tmp3 VARCHAR(MAX);
DECLARE @query_tmp4 VARCHAR(MAX);

DECLARE @areacode NVARCHAR(3);
DECLARE @dblink NVARCHAR(30);
DECLARE @dbname NVARCHAR(30);

SET NOCOUNT ON;
BEGIN TRY --INSERT INTO TEMP SALES ORDER
	BEGIN TRANSACTION;
		TRUNCATE TABLE iSMSBV1_SalesOrder_iSMS;

		IF CURSOR_STATUS('global', 'c_server') >= 0
		BEGIN
			CLOSE c_server;
			DEALLOCATE c_server;
		END;

		DECLARE c_server CURSOR FOR
		SELECT DISTINCT db_link,db_name,area_code FROM iSMSBV1_ServerConfig Where server_type='DEV'

		OPEN c_server;
		FETCH NEXT FROM c_server INTO @dblink,@dbname,@areacode;

		WHILE @@FETCH_STATUS=0
		BEGIN --LOOP GATHER DATA
			
			BEGIN --CREATE QUERY SALES ORDER
			    
				SET @query_tmp1 = '
				INSERT INTO iSMSBV1_Receipt_iSMS([ReceiptId], [ReceiptCode], [ReceiptDescription], [ReceiptDate], [ReceiptState], [ReceiptAmountDocCur], [ReceiptDocument_CurrencyId], [ReceiptAmountBasCur], [ReceiptBase_CurrencyId], [ReceiptAmountSbsCur], [ReceiptSndBase_CurrencyId], [ReceiptOutstandingAmountDocCur], [Receipt_ReceiptTypeId], [Receipt_BusnOperationSiteId], [Receipt_CustomerId], [Receipt_PaymentFormId], [Receipt_CancellationReasonId], [Receipt_BankId], [Receipt_BankBranchId], [ReceiptDueDate], [ReceiptBankAccount], [ReceiptReferenceNumber], [ReceiptLegalNumber], [ReceiptPosted], [ReceiptPrinted], [Receipt_ReconciliationItemId], [ReceiptModUserId], [ReceiptModDate], [ReceiptDDMSiteId], [ReceiptDDMBatch], [ReceiptConfirmationNumber], [Receipt_VisitId], [ReceiptCashLimitApprovalCode], [ReceiptCashLimitDifference], [ReceiptCollection],AyoReceiptCode)
				select
				newid() ReceiptId,
				CASE 
					WHEN ISNULL(ps.receipt_code ,'''') <> '''' THEN ps.receipt_code
					ELSE CONCAT(RTRIM(LEFT(pr.customer_code,3)),FORMAT((rx.CodeNumberCounterCounter + 1) + (ROW_NUMBER() OVER(ORDER BY PR.updated_at) -1),''0000000'')) 	
				END ReceiptCode,
				''AYO'' ReceiptDescription,
				pr.receipt_date ReceiptDate,
				pr.status ReceiptState,
				pr.receipt_amount AS ReceiptAmountDocCur,
				''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS ReceiptDocument_CurrencyId,
				pr.receipt_amount AS ReceiptAmountBasCur,
				''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS ReceiptBase_CurrencyId,
				pr.receipt_amount AS ReceiptAmountSbsCur,
				''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS ReceiptSndBase_CurrencyId,
				pr.receipt_amount AS ReceiptOutstandingAmountDocCur,
				''4FAB9D63-E46B-4E90-B833-430B895C8178'' AS Receipt_ReceiptTypeId,
				Position.PositionOwner_BusnOperationSiteId AS Receipt_BusnOperationSiteId,
				Customer.CustomerId AS Receipt_CustomerId,
				paymentForm.PaymentFormId AS Receipt_PaymentFormId,
				cr.CancellationReasonId AS Receipt_CancellationReasonId,
				NULL AS Receipt_BankId,
				NULL AS Receipt_BankBranchId,
				pr.receipt_due_date AS ReceiptDueDate,
				'''' AS ReceiptBankAccount,
				pr.receipt_reference_number AS ReceiptReferenceNumber,
				pr.receipt_legal_number AS ReceiptLegalNumber,
				0 AS ReceiptPosted,
				0 AS ReceiptPrinted,
				NULL AS Receipt_ReconciliationItemId,
				''EA8DA450-4564-4359-9D08-DCDB3591AD16'' AS ReceiptModUserId,
				getdate() AS ReceiptModDate,
				ddm.SiteInfo_DDMSiteId AS ReceiptDDMSiteId,
				ddm.SiteInfoDDMBatch AS ReceiptDDMBatch,
				NULL AS ReceiptConfirmationNumber,
				NULL AS Receipt_VisitId,
				'''' AS ReceiptCashLimitApprovalCode,
				0 AS ReceiptCashLimitDifference,
				case when pr.receipt_reference_number = ''ayo collection'' then 1 else 0 end  AS ReceiptCollection,
				pr.ayo_receipt_code
				from [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentRaw] pr with (nolock)
				LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentResult] ps with (nolock) on pr.ayo_receipt_code = ps.ayo_receipt_code
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.Customer with (nolock) ON Customer.CustomerCode = pr.customer_code
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.CustomerGeoTreeArea with (nolock) ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.PositionGeoTreeArea with (nolock) ON CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId = PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.Position with (nolock) ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.paymentForm ON paymentForm.PaymentFormCode = pr.payment_form_code'
				SET @query_tmp2=
				' CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM ['+@dblink+'].'+@dbname+'.dbo.SiteInfo WHERE RIGHT(SiteInfoDDMSiteDescription,3) = ''' + @areacode + ''') ddm
				LEFT JOIN ['+@dblink+'].'+@dbname+'.dbo.CancellationReason cr on cr.CancellationReasonDescription = RTRIM(pr.cancellation_reason)
				CROSS APPLY (
					SELECT
					CodeNumberCounterCounter,
					CodeNumberCounterDigitCount
					FROM ['+@dblink+'].'+@dbname+'.dbo.CodeNumberCounter c
					WITH (ROWLOCK)  where c.CodeNumberCounterCode=''receipt''
				) rx
				WHERE ISNULL(ps.receipt_code,'''') = '''' AND RIGHT(pr.area_code,3) = ''' + @areacode + '''
				';
				
				--PRINT CONCAT(@query_tmp1,@query_tmp2,CHAR(13) + CHAR(10))
				exec (@query_tmp1+@query_tmp2);
			END
			--PRINT CONCAT(@dblink,' ',@dbname,' ',@areacode)
			FETCH NEXT FROM c_server INTO @dblink, @dbname, @areacode;
		END
		CLOSE c_server
		DEALLOCATE c_server
		PRINT 'INSERT INTO TEMP RECEIPT DONE'

		DECLARE @TOTALDATARAW INT;
		DECLARE @TOTALDATARECEIPT INT;

		SET @TOTALDATARECEIPT = (SELECT COUNT(1) FROM ISMSINTDB_ID.dbo.iSMSBV1_Receipt_iSMS);
		SET @TOTALDATARAW = (SELECT COUNT(1) FROM ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw);
		IF(@TOTALDATARAW <> @TOTALDATARECEIPT)
		BEGIN
			 THROW 50000, 'TOTAL DATA NOT MATCH BETWEEN RAW DATA SO AND SALES ORDER CREATED', 1;
		END
	COMMIT TRANSACTION;
END TRY
BEGIN CATCH
-- Rollback the transaction if an error occurs
	ROLLBACK TRANSACTION;

	-- Handle the error
	DECLARE @ErrorMessage NVARCHAR(4000);
	DECLARE @ErrorSeverity INT;
	DECLARE @ErrorState INT;

	SELECT 
		@ErrorMessage = ERROR_MESSAGE(),
		@ErrorSeverity = ERROR_SEVERITY(),
		@ErrorState = ERROR_STATE();

	-- You can log the error message or take other actions here
	RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
END CATCH;