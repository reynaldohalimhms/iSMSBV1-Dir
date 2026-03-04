USE ISMSINTDB_ID;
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
		--'$$ENVIRONMENT$$'

		OPEN c_server;
		FETCH NEXT FROM c_server INTO @dblink,@dbname,@areacode;

		WHILE @@FETCH_STATUS=0
		BEGIN --LOOP GATHER DATA
			
			BEGIN --CREATE QUERY SALES ORDER
				SET @query_tmp1 = '
				INSERT INTO iSMSBV1_SalesOrderInvoice_iSMS([AreaCode], [AyoSOCode], [AyoInvoiceCode], [AyoInvoiceCodeTrans], [SalesOrderCode], [InvoiceId], [InvoiceCode], [InvoiceIssueDate], [InvoiceLegalNumber], [Invoice_SalesOrderId], [Invoice_BusnOperationSiteId], [InvoiceDocumentCurrency_CurrencyId], [InvoiceNetAmountDocCur], [InvoiceOutStandingAmountDocCur], [InvoiceBaseCurrency_CurrencyId], [InvoiceNetAmountBasCur], [InvoiceOriginal_CurrencyId], [InvoiceSecondaryBase_CurrencyId], [InvoiceNetAmountSbsCur], [Invoice_SalesTypeId], [InvoiceBilling_CustomerId], [InvoicePaying_CustomerId], [Invoice_PriceListId], [InvoicePosted], [InvoicePrinted], [Invoice_CancellationReasonId], [InvoiceSalesOrderCopy], [InvoiceDueDate], [InvoiceAutoNumber], [InvoiceSkipLegalNumber], [InvoicePrefixCounter], [InvoicePositionSpecificCounter], [InvoiceIsGroupInvoice], [InvoiceStatus], [InvoiceModUserId], [InvoiceModDate], [InvoiceDDMSiteId], [InvoiceDDMBatch], [InvoiceNumberOfPrints], [InvoiceCustomerNameInTaxID], [InvoiceCustomerAddressInTaxID], [InvoiceCustomerEmailAddress], [InvoiceCustomerIsPKP], [InvoiceTaxNumber], [InvoiceCustomerTaxNumber])
				SELECT DISTINCT
				   RIGHT(sor.customer_area, 3) AreaCode,
				   sor.ayo_so_code AyoSOCode,
				   i.ayo_invoice_code AyoInvoiceCode,
				   ir.ayo_invoice_code AyoInvoiceCodeTrans,
				   sor.sales_order_code SalesOrderCode,
				   newid() InvoiceId,
				   CASE 
						WHEN ISNULL(ir.ayo_invoice_code,'''') <> '''' THEN ir.ayo_invoice_code
						ELSE CONCAT(RTRIM(RIGHT(sor.customer_area,3)),FORMAT((rx.CodeNumberCounterCounter + 1) + (ROW_NUMBER() OVER(ORDER BY ir.updated_at) -1),''0000000'')) 	
					END InvoiceCode,
					so.SalesOrderDeliveryDate AS InvoiceIssueDate,
					i.invoice_legal_number AS InvoiceLegalNumber,
					so.salesorderId AS Invoice_SalesOrderId,
					SalesOrder_BusnOperationSiteId AS Invoice_BusnOperationSiteId,
					''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS InvoiceDocumentCurrency_CurrencyId,
					so.SalesOrderNetAmountDocCur AS InvoiceNetAmountDocCur,
					so.SalesOrderNetAmountDocCur AS InvoiceOutStandingAmountDocCur,
					''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS InvoiceBaseCurrency_CurrencyId,
					so.SalesOrderNetAmountDocCur AS InvoiceNetAmountBasCur,
					''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS InvoiceOriginal_CurrencyId,
					''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS InvoiceSecondaryBase_CurrencyId,
					so.SalesOrderNetAmountDocCur AS InvoiceNetAmountSbsCur,
					so.SalesOrder_SalesTypeId AS Invoice_SalesTypeId,
					so.SalesOrder_CustomerId AS InvoiceBilling_CustomerId,
					so.SalesOrder_CustomerId AS InvoicePaying_CustomerId,
					so.SalesOrder_PriceListId AS Invoice_PriceListId,
					0 AS InvoicePosted,
					1 AS InvoicePrinted,
					NULL AS Invoice_CancellationReasonId,
					1 AS InvoiceSalesOrderCopy,
					pr.receipt_due_date AS InvoiceDueDate,
					1 AS InvoiceAutoNumber,
					0 AS InvoiceSkipLegalNumber,
					1 AS InvoicePrefixCounter,
					1 AS InvoicePositionSpecificCounter,
					1 AS InvoiceIsGroupInvoice,
					CASE 
						WHEN so.SalesOrderReferenceNumber IS NULL THEN ''O''
						ELSE 
							CASE WHEN ct.CustomerTypeCode IN (''LAMPHOP'',''GT'') THEN ''I''
							ELSE ''C''
							END
						END 
					AS InvoiceStatus
					,''EA8DA450-4564-4359-9D08-DCDB3591AD16'' AS InvoiceModUserId,
					getdate() AS InvoiceModDate,
					so.SalesOrderDDMSiteId AS InvoiceDDMSiteId,
					so.SalesOrderDDMBatch AS InvoiceDDMBatch,
					1 AS InvoiceNumberOfPrints,
					'''' AS InvoiceCustomerNameInTaxID,
					'''' AS InvoiceCustomerAddressInTaxID,
					'''' AS InvoiceCustomerEmailAddress,
					Customer.CustomerIsPKP AS InvoiceCustomerIsPKP,
					'''' AS InvoiceTaxNumber,
					Customer.CustomerTaxNumber AS InvoiceCustomerTaxNumber
				FROM ['+@dblink+'].'+@dbname+'.SalesOrder so
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult sor on sor.sales_order_code = so.SalesOrderCode';
				SET @query_tmp2='
				INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceProductRaw] soip on soip.ayo_so_code = sor.ayo_so_code
				INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw]  i ON i.ayo_invoice_code = soip.ayo_invoice_code
				LEFT JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceResult]  ir ON ir.ayo_invoice_code = i.ayo_invoice_code
				LEFT JOIN ISMSINTDB_ID.dbo.[iSMSBV1_InvoicePaymentRaw] ipr on ipr.ayo_invoice_code = i.ayo_invoice_code
				LEFT JOIN ISMSINTDB_ID.dbo.[iSMSBV1_PaymentRaw] pr on pr.ayo_receipt_code = ipr.ayo_receipt_code
				INNER JOIN Customer ON Customer.CustomerId = so.SalesOrder_CustomerId
				INNER JOIN CustomerType ct on Customer.Customer_CustomerTypeId = ct.CustomerTypeId
				INNER JOIN CustomerGeoTreeArea ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
				INNER JOIN PositionGeoTreeArea ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
				INNER JOIN Position ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId
				CROSS APPLY (
					SELECT
					CodeNumberCounterCounter,
					CodeNumberCounterDigitCount
					FROM dbo.CodeNumberCounter c
					WITH (ROWLOCK)  where c.CodeNumberCounterCode=''INVOICE''
				) rx
				where CustomerGeoTreeArea_GeoTreeId = ''EBCFD9D8-F9D0-4677-B101-FE1C43F4E78E'' AND RIGHT(sor.customer_area,3) = ''' + @areacode + '''';

				PRINT CONCAT(@query_tmp1 ,@query_tmp2,CHAR(13) + CHAR(10))

			    exec (@query_tmp1+@query_tmp2);
			END
			--PRINT CONCAT(@dblink,' ',@dbname,' ',@areacode)
			FETCH NEXT FROM c_server INTO @dblink, @dbname, @areacode;
		END
		CLOSE c_server
		DEALLOCATE c_server
		PRINT 'INSERT INTO TEMP SALES ORDER DONE'

		DECLARE @TOTALDATARAW INT;
		DECLARE @TOTALDATASO INT;

		SET @TOTALDATASO = (SELECT COUNT(1) FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS);
		SET @TOTALDATARAW = (SELECT COUNT(1) FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRAW);
		IF(@TOTALDATARAW <> @TOTALDATASO)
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