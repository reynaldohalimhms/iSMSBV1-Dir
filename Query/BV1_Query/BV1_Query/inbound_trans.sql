USE SMSINDONESIA_SUB_PRD;
DECLARE @env varchar(3) = 'DEV';
DECLARE @areacode varchar(3) = 'SUB';
DECLARE @dbname varchar(50) = 'SMSINDONESIA_SUB_DEV';
DECLARE @filename varchar(40) = 'transaction_1108_20240819111029.zip';

DECLARE @MaxSalesOrderCode varchar(20)
DECLARE @MaxSalesOrderInvoiceCode varchar(20)
DECLARE @MaxReceiptCode varchar(20)
DECLARE @MaxReceiptInvoiceCode varchar(20)
DECLARE @MaxMovementCode varchar(20)

DECLARE @query_tmp_so VARCHAR(MAX);
DECLARE @query_tmp_so_update VARCHAR(MAX);
DECLARE @query_tmp_counter VARCHAR(MAX);
DECLARE @query_tmp_log VARCHAR(MAX);

DECLARE @query_tmp_po VARCHAR(MAX);

DECLARE @query_tmp VARCHAR(MAX);
DECLARE @query_tmp1 VARCHAR(MAX);
DECLARE @query_tmp2 VARCHAR(MAX);
DECLARE @query_tmp3 VARCHAR(MAX);
DECLARE @query_tmp4 VARCHAR(MAX);

DECLARE @start_job DATETIME = getdate();
DECLARE @end_job DATETIME

DECLARE @ErrorLog TABLE (
    [file_name] [varchar](40),
	exec_start datetime,
	exec_end datetime,
	msg varchar(max)
);
declare  @so_err varchar(max);
DECLARE @xx_err VARCHAR(MAX);

BEGIN  
	PRINT 'CALL SP INSERT ISMS SO TEMP'
	exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_SalesOrderTemp] @Environment=@env

	--PRINT 'CALL SP INSERT ISMS SO INVOICE TEMP'
	--exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_SalesOrderInvoiceTemp] @Environment=@env

	--PRINT 'CALL SP [sp_iSMSBV1_ReceiptTemp]'
	--exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_ReceiptTemp] @Environment=@env

	--PRINT 'CALL SP [sp_iSMSBV1_ReceiptInvoiceTemp]'
	--exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_ReceiptInvoiceTemp] @Environment=@env

	--PRINT 'CALL [sp_iSMSBV1_PurchaseOrderTemp]'
	--exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_PurchaseOrderTemp] @Environment=@env

END  
 
BEGIN TRY --INSERT INTO OTHER ACTION
BEGIN TRANSACTION;
 --   BEGIN TRY -- NO 1: CALL SP INSERT ISMS SO TEMP
	--	PRINT 'CALL SP INSERT ISMS SO TEMP'
	--	exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_SalesOrderTemp] @Environment=@env
	--END TRY
	--BEGIN CATCH
 --       -- Custom error message for the log table insert
 --       DECLARE @so_err NVARCHAR(4000) = 'Error in CALL SP sp_iSMSBV1_SalesOrderTemp: ' + ERROR_MESSAGE();
 --       THROW 50000, @so_err, 1;
 --   END CATCH;

	BEGIN TRY -- NO 2: INSERT INTO SALES ORDER
		PRINT 'INSERT INTO SALES ORDER'
			INSERT INTO dbo.SalesOrder(SalesOrderId,SalesOrderCode ,SalesOrder_BusnOperationSiteId ,SalesOrder_CustomerId ,SalesOrderDelivery_CustomerId ,SalesOrderBilling_CustomerId ,SalesOrderPaying_CustomerId ,SalesOrder_SalesTypeId ,SalesOrder_MovementTypeId ,SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate ,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,SalesOrder_PriceListId ,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,SalesOrderStatus ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID)
			SELECT DISTINCT CAST(c.SalesOrderId AS UNIQUEIDENTIFIER)SalesOrderId,SalesOrderCode ,CAST(SalesOrder_BusnOperationSiteId AS UNIQUEIDENTIFIER) SalesOrder_BusnOperationSiteId ,CAST(SalesOrder_CustomerId AS UNIQUEIDENTIFIER)SalesOrder_CustomerId ,CAST(SalesOrderDelivery_CustomerId AS UNIQUEIDENTIFIER)SalesOrderDelivery_CustomerId ,CAST(SalesOrderBilling_CustomerId AS UNIQUEIDENTIFIER)SalesOrderBilling_CustomerId ,CAST(SalesOrderPaying_CustomerId AS UNIQUEIDENTIFIER)SalesOrderPaying_CustomerId ,CAST(SalesOrder_SalesTypeId AS UNIQUEIDENTIFIER)SalesOrder_SalesTypeId ,CAST(SalesOrder_MovementTypeId AS UNIQUEIDENTIFIER) SalesOrder_MovementTypeId ,CAST(SalesOrder_ContactId AS UNIQUEIDENTIFIER)SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate ,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,CAST(SalesOrder_CancellationReasonId AS UNIQUEIDENTIFIER) SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,CAST(SalesOrder_PriceListId AS UNIQUEIDENTIFIER) ,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,'O' ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a WITH (NOLOCK)
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b WITH (NOLOCK) on a.ayo_so_code = b.ayo_so_code
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code
			WHERE ISNULL(b.ayo_so_code,'') = '' AND ISNULL(c.SalesOrderCode,'') <> ''
			AND RIGHT(a.area_code,3)= @areacode --AND a.sales_order_status = 'O'
			 
		PRINT 'INSERT INTO SALES ORDER DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
		PRINT ERROR_MESSAGE()
        set @so_err  = 'Error in logic insert into salesorder: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY--UPDATE CODE COUNTER SO
		PRINT 'UPDATE CODE COUNTER'
		SET @MaxSalesOrderCode = (SELECT MAX(SalesOrderCode) FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a 
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE RIGHT(a.area_code,3)= ''+@areacode+'')

		--select * from CodeNumberCounter where CodeNumberCounterCode='salesorder' --2291505
		IF(ISNULL(@MaxSalesOrderCode,'')) <> ''
		BEGIN
		    DECLARE @Current_MaxSalesOrderCode INT = CONVERT(INT, RIGHT(@MaxSalesOrderCode,7));
			DECLARE @Master_MaxSalesOrderCode INT;
			SET @Master_MaxSalesOrderCode = (SELECT CodeNumberCounterCounter FROM dbo.CodeNumberCounter WHERE CodeNumberCounterCode='salesorder');
			PRINT CONCAT('CURRENT:',@Current_MaxSalesOrderCode);
			PRINT CONCAT('MASATER:',@Master_MaxSalesOrderCode);
			IF(@Current_MaxSalesOrderCode > @Master_MaxSalesOrderCode)
			BEGIN
				UPDATE dbo.CodeNumberCounter SET CodeNumberCounterCounter= RIGHT(@MaxSalesOrderCode,7),CodeNumberCounterModDate=getdate(),CodeNumberCounterModUserId='EA8DA450-4564-4359-9D08-DCDB3591AD16' 
				WHERE CodeNumberCounterCode='salesorder';
				PRINT 'UPDATE CODE COUNTER SUCCESS'
			END
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err  = 'Error in logic COUNTER salesorder: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY -- ADD LOG SALES ORDER
		PRINT 'ADD LOG SALES ORDER'
	 
		;WITH SalesOrderLog As (
			SELECT DISTINCT STATE AS SalesOrderStatusLogStatus, SalesOrder.SalesOrderId AS SalesOrderStatusLog_SalesOrderId, 'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderStatusLogModUserId, ModDate AS SalesOrderStatusLogModDate, 
			SalesOrder.SalesOrderDDMSiteId AS SalesOrderStatusLogDDMSiteId, SalesOrder.SalesOrderDDMBatch AS SalesOrderStatusLogDDMBatch,
			CustomerType.CustomerTypeCode,isms.SalesOrderCode
			FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS isms
			OUTER APPLY (
				SELECT 'O' STATE, getdate() ModDate
				UNION SELECT 'C', dateadd(s, 1, getdate()) ModDate
				UNION SELECT 'S', dateadd(s, 2, getdate()) ModDate
				UNION SELECT 'E', dateadd(s, 3, getdate()) ModDate
			) [STATUS]
			LEFT JOIN dbo.SalesOrder with (nolock) ON SalesOrder.SalesOrderId = isms.SalesOrderId
			INNER JOIN dbo.Customer with (nolock) ON Customer.CustomerId = SalesOrder.SalesOrder_CustomerId
			INNER JOIN dbo.CustomerType with (nolock) ON CustomerType.CustomerTypeId = Customer.Customer_CustomerTypeId
			)
		INSERT INTO dbo.SalesOrderStatusLog(SalesOrderStatusLogId,SalesOrderStatusLogStatus,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch)
		Select newid(),SalesOrderStatusLogStatus,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch from SalesOrderLog
		WHERE 
		LEFT(SalesOrderLog.SalesOrderCode,3) = @areacode
		AND ((CustomerTypeCode IN ('GT', 'LAMPHOP') AND SalesOrderStatusLogStatus IN ('O', 'C', 'S', 'E')) 
		OR (CustomerTypeCode NOT IN ('GT', 'LAMPHOP') AND salesOrderStatusLogStatus IN ('O', 'C')) 
		OR (SalesOrderStatusLogStatus IN ('O', 'C', 'S')))
		PRINT 'ADD LOG SALES ORDER SUCCESS'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic insert into SalesOrderStatusLog: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;
 
	BEGIN --INSERT TO SALESORDER HISTORY LINK AYO
		PRINT 'INSERT TO SALESORDER HISTORY LINK AYO'
		INSERT INTO ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderResult](sales_order_id,[sales_order_code], [salesman_code], [salesman_name], [bppb_number], [sales_type], [customer_code], [sales_point_code], [area_code], [sales_order_date], [delivery_date], [price_list_code], [sales_order_net_amount], [sales_order_status], [cancellation_reason], [confirmation_no_block_customer], [sales_order_ipad_order_id], [sales_order_booking_id], [approval_status], [ayo_so_code], [updated_at], [csv_filename], [file_sequence],dbname,exec_success)
		SELECT c.SalesOrderId, c.SalesOrderCode, a.[salesman_code], a.[salesman_name], a.[bppb_number], a.[sales_type], a.[customer_code], a.[sales_point_code], a.[area_code], a.[sales_order_date], a.[delivery_date], a.[price_list_code], a.[sales_order_net_amount], a.[sales_order_status], a.[cancellation_reason], a.[confirmation_no_block_customer], a.[sales_order_ipad_order_id], a.[sales_order_booking_id], a.[approval_status], a.[ayo_so_code], a.[updated_at], a.[csv_filename], a.[file_sequence],@dbname,1 
		FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a WITH (NOLOCK)
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b WITH (NOLOCK) on a.ayo_so_code = b.ayo_so_code
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE ISNULL(b.ayo_so_code,'') = '' AND ISNULL(c.SalesOrderCode,'') <> '';

		UPDATE so
		SET so.SalesOrderStatus= 'C'
		FROM SalesOrder so
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b on so.SalesOrderId  = b.sales_order_id 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw r on 
		CASE 
			WHEN ISNULL(r.sales_order_code,'') <> '' THEN r.sales_order_code ELSE r.ayo_so_code  
		END = 
		CASE 
			WHEN ISNULL(r.sales_order_code,'') <> '' THEN b.sales_order_code ELSE b.ayo_so_code 
		END
		where RIGHT(r.area_code,3) = @areacode  

		PRINT 'INSERT TO SALESORDER HISTORY LINK AYO DONE'
	END

	BEGIN TRY -- ADD LOG SALES ORDER
		PRINT 'ADD LOG SALES ORDER'
	 
		INSERT INTO dbo.SalesOrderStatusLog(SalesOrderStatusLogId,SalesOrderStatusLogStatus,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch)
		Select newid() SalesOrderStatusLogId,'C' SalesOrderStatusLogStatus, so.SalesOrderId SalesOrderStatusLog_SalesOrderId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' SalesOrderStatusLogModUserId,GETDATE() SalesOrderStatusLogModDate,so.SalesOrderDDMSiteId ,so.SalesOrderDDMBatch  
		FROM SalesOrder so
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b on so.SalesOrderId  = b.sales_order_id 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw r on 
		CASE 
			WHEN ISNULL(r.sales_order_code,'') <> '' THEN r.sales_order_code ELSE r.ayo_so_code  
		END = 
		CASE 
			WHEN ISNULL(r.sales_order_code,'') <> '' THEN b.sales_order_code ELSE b.ayo_so_code 
		END
		where RIGHT(r.area_code,3) = @areacode  
		 
		PRINT 'ADD LOG SALES ORDER SUCCESS'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic insert into SalesOrderStatusLog: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;


	BEGIN TRY --INSERT SALES ORDER ITEM
	    PRINT 'INSERT SALES ORDER ITEM'
				INSERT INTO SalesOrderProduct (
				SalesOrderProductId,
				SalesOrderProduct_SalesOrderProductId,
				SalesOrderProduct_SalesOrderId,
				SalesOrderProduct_ProductConversionRuleId,
				SalesOrderProductQuantity,
				SalesOrderProductRemainingQuantity,SalesOrderProductGrossAmountDocCur,SalesOrderProductGrossAmountBasCur,
				SalesOrderProductGrossAmountSbsCur,
				SalesOrderProductGrossAmountOrgCur,
				SalesOrderProductNetAmountDocCur,
				SalesOrderProductNetAmountBasCur,
				SalesOrderProductNetAmountSbsCur,
				SalesOrderProductNetAmountOrgCur,
				SalesOrderProductIsFreeItem,
				SalesOrderProduct_DiscountId,
				SalesOrderProductModUserId,
				SalesOrderProductModDate,
				SalesOrderProductDDMSiteId,
				SalesOrderProductDDMBatch)
				SELECT
				NEWID() AS SalesOrderProductId,
				NULL AS SalesOrderProduct_SalesOrderProductId,
				so.SalesOrderid AS SalesOrderProduct_SalesOrderId,
				pr.ProductConversionRuleId AS SalesOrderProduct_ProductConversionRuleId,
				sopr.quantity AS SalesOrderProductQuantity,
				sopr.quantity AS SalesOrderProductRemainingQuantity,
				sopr.quantity * pp.PricelistProductPrice AS SalesOrderProductGrossAmountDocCur,
				sopr.quantity * pp.PricelistProductPrice AS SalesOrderProductGrossAmountBasCur,
				sopr.quantity * pp.PricelistProductPrice AS SalesOrderProductGrossAmountSbsCur,
				sopr.quantity * pp.PricelistProductPrice AS SalesOrderProductGrossAmountOrgCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountDocCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountBasCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountSbsCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountOrgCur,
				0 AS SalesOrderProductIsFreeItem,
				NULL AS SalesOrderProduct_DiscountId,
				'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderProductModUserId,
				getdate() AS SalesOrderProductModDate,
				SO.SalesOrderDDMSiteId AS SalesOrderProductDDMSiteId,
				so.SalesOrderDDMBatch AS SalesOrderProductDDMSiteId
				FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sor
				LEFT JOIN SalesOrder sox WITH (NOLOCK) ON sox.SalesOrderCode = sor.sales_order_code
				INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderProductRaw] sopr on sopr.ayo_so_code = sor.ayo_so_code
				INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrder_iSMS so On So.SalesOrderCode = sor.sales_order_code
				LEFT JOIN SalesOrderProduct sop WITH (NOLOCK) on sop.SalesOrderProduct_SalesOrderId = sox.SalesOrderId
				INNER JOIN Product p with (nolock) on p.productcode = sopr.product_code
				INNER JOIN ProductConversionRule pr with (nolock) ON p.ProductId = pr.ProductConversionRule_ProductId 
				INNER JOIN UnitOfMeasure UOM with (nolock) ON pr.ProductConversionRule_UnitOfMeasureId = UOM.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
				LEFT JOIN PriceListProduct PP with (nolock) ON pr.ProductConversionRuleId = pp.PriceListProduct_ProductConversionRuleId AND pp.PriceListProduct_PriceListId = SO.SalesOrder_PriceListId
				WHERE RIGHT(sor.area_code,3) = @areacode AND ISNULL(sop.SalesOrderProductDDMBatch,'') = ''
		 PRINT 'INSERT SALES ORDER ITEM DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into [SalesOrderItem]: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --CALL SP INSERT ISMS SO INVOICE TEMP
		PRINT 'CALL SP INSERT ISMS SO INVOICE TEMP'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_SalesOrderInvoiceTemp] @Environment=@env
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP INSERT ISMS SO INVOICE TEMP: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT SO INVOICE
		PRINT 'INSERT INVOICE'
		INSERT INTO Invoice(InvoiceId,InvoiceCode,InvoiceIssueDate,InvoiceLegalNumber,Invoice_SalesOrderId,Invoice_BusnOperationSiteId,InvoiceDocumentCurrency_CurrencyId,
		InvoiceNetAmountDocCur,InvoiceOutStandingAmountDocCur,InvoiceBaseCurrency_CurrencyId,
		InvoiceNetAmountBasCur,InvoiceOriginal_CurrencyId,
		InvoiceSecondaryBase_CurrencyId,InvoiceNetAmountSbsCur,Invoice_SalesTypeId,InvoiceBilling_CustomerId,
		InvoicePaying_CustomerId,Invoice_PriceListId,InvoicePosted,InvoicePrinted,Invoice_CancellationReasonId,InvoiceSalesOrderCopy,
		InvoiceDueDate,InvoiceAutoNumber,InvoiceSkipLegalNumber,
		InvoicePrefixCounter,InvoicePositionSpecificCounter,InvoiceIsGroupInvoice,
		InvoiceStatus,InvoiceModUserId,InvoiceModDate,InvoiceDDMSiteId,InvoiceDDMBatch,InvoiceNumberOfPrints,InvoiceCustomerNameInTaxID,
		InvoiceCustomerAddressInTaxID,InvoiceCustomerEmailAddress,InvoiceCustomerIsPKP,InvoiceTaxNumber,InvoiceCustomerTaxNumber)

		SELECT 
		DISTINCT InvoiceId,InvoiceCode,InvoiceIssueDate,InvoiceLegalNumber,Invoice_SalesOrderId,Invoice_BusnOperationSiteId,InvoiceDocumentCurrency_CurrencyId,
		InvoiceNetAmountDocCur,InvoiceOutStandingAmountDocCur,InvoiceBaseCurrency_CurrencyId,
		InvoiceNetAmountBasCur,InvoiceOriginal_CurrencyId,
		InvoiceSecondaryBase_CurrencyId,InvoiceNetAmountSbsCur,Invoice_SalesTypeId,InvoiceBilling_CustomerId,
		InvoicePaying_CustomerId,Invoice_PriceListId,InvoicePosted,InvoicePrinted,Invoice_CancellationReasonId,InvoiceSalesOrderCopy,
		InvoiceDueDate,InvoiceAutoNumber,InvoiceSkipLegalNumber,
		InvoicePrefixCounter,InvoicePositionSpecificCounter,InvoiceIsGroupInvoice,
		InvoiceStatus,InvoiceModUserId,InvoiceModDate,InvoiceDDMSiteId,InvoiceDDMBatch,InvoiceNumberOfPrints,InvoiceCustomerNameInTaxID,
		InvoiceCustomerAddressInTaxID,InvoiceCustomerEmailAddress,InvoiceCustomerIsPKP,InvoiceTaxNumber,InvoiceCustomerTaxNumber
		FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] tmp WHERE ISNULL(tmp.AyoInvoiceCodeTrans,'') = ''
		PRINT 'INSERT INVOICE DONE'
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in logic INSERT into [iNVOICE]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY--UPDATE CODE COUNTER SO INVOICE
		PRINT 'UPDATE CODE COUNTER'
		SET @MaxSalesOrderInvoiceCode = (SELECT max(InvoiceCode) from [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] tmp WHERE tmp.areacode=@areacode)

		--select * from CodeNumberCounter where CodeNumberCounterCode='salesorder' --2291505
		IF(ISNULL(@MaxSalesOrderInvoiceCode,'')) <> ''
		BEGIN
			DECLARE @Current_MaxSalesOrderInvoiceCode INT = CONVERT(INT, RIGHT(@MaxSalesOrderInvoiceCode,7));
			DECLARE @Master_MaxSalesOrderInvoiceCode INT;
			SET @Master_MaxSalesOrderInvoiceCode = (SELECT CodeNumberCounterCounter FROM dbo.CodeNumberCounter WHERE CodeNumberCounterCode='INVOICE');
			IF(@Current_MaxSalesOrderInvoiceCode > @Master_MaxSalesOrderInvoiceCode)
			BEGIN
				UPDATE dbo.CodeNumberCounter SET CodeNumberCounterCounter= RIGHT(@MaxSalesOrderInvoiceCode,7),CodeNumberCounterModDate=getdate(),CodeNumberCounterModUserId='EA8DA450-4564-4359-9D08-DCDB3591AD16' 
				WHERE CodeNumberCounterCode='salesorder';
				PRINT 'UPDATE CODE COUNTER SUCCESS'
			END
		END
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in UPDATE COUNTER [iNVOICE]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --INSERT LOGGER INVOICE
		PRINT 'INSERT LOGGER INVOICE'
		INSERT INTO invoicestatuslog (InvoiceStatusLogId,InvoiceStatusLogStatus,InvoiceStatusLog_InvoiceId,InvoiceStatusLog_GroupInvoiceId,InvoiceStatusLogModUserId,InvoiceStatusLogModDate,InvoiceStatusLogDDMSiteId,InvoiceStatusLogDDMBatch)
		SELECT newid() AS InvoiceStatusLogId,
		STATUS.STATE AS InvoiceStatusLogStatus,
		i.invoiceid AS InvoiceStatusLog_InvoiceId,
		NULL AS InvoiceStatusLog_GroupInvoiceId,
		'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS InvoiceStatusLogModUserId
		,STATUS.ModDate AS InvoiceStatusLogModDate,
		i.InvoiceDDMSiteId AS InvoiceStatusLogDDMSiteId,
		i.InvoiceDDMBatch AS InvoiceStatusLogDDMBatch
		FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] isms_i WITH (NOLOCK)
		INNER JOIN Invoice i WITH (NOLOCK) ON isms_i.InvoiceId = i.InvoiceId
		INNER JOIN SalesOrder s WITH (NOLOCK) on s.SalesOrderId = i.Invoice_SalesOrderId
		INNER JOIN Customer c WITH (NOLOCK) on c.CustomerId = s.SalesOrder_CustomerId
		INNER JOIN CustomerType ct  WITH (NOLOCK) on ct.CustomerTypeId = c.Customer_CustomerTypeId
		CROSS JOIN (
		SELECT 'O' STATE ,getdate() ModDate
		UNION
		SELECT 'I',dateadd(s, 1, getdate()) ModDate
		) STATUS
		WHERE 
		ISNULL(isms_i.AyoInvoiceCodeTrans,'') = '' AND ( 
		(ct.CustomerTypeCode IN ('GT','LAMPHOP') AND s.SalesOrderReferenceNumber IS NOT NULL AND STATUS.STATE IN ('O','I'))
		OR (ct.CustomerTypeCode NOT IN ('GT','LAMPHOP') AND s.SalesOrderReferenceNumber IS NOT NULL AND STATUS.STATE IN ('O'))
		OR (s.SalesOrderReferenceNumber IS NULL AND STATUS.STATE IN ('O')))
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [iSMSBV1_SalesOrderInvoiceResult]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --INSERT INTO INVOICE LINK
		PRINT 'INSERT INTO INVOICE LINK'
		INSERT INTO ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceResult](invoice_id,[invoice_code], [sales_order_code], [sales_type], [invoice_legal_number], [customer_code], [invoice_issue_date], [price_list_code], [invoice_net_amount], [status], [cancellation_reason], [ayo_invoice_code], [updated_at], [csv_filename], [file_sequence])
		SELECT DISTINCT tmp.InvoiceId, tmp.InvoiceCode invoice_code, tmp.SalesOrderCode sales_order_code, i.[sales_type], i.[invoice_legal_number], i.[customer_code], i.[invoice_issue_date], i.[price_list_code], i.[invoice_net_amount], i.[status], i.[cancellation_reason], i.[ayo_invoice_code], i.[updated_at], i.[csv_filename], i.[file_sequence]
		FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] i
		INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceProductRaw] iprod on i.ayo_invoice_code = iprod.ayo_invoice_code
		LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] tmp on tmp.AyoInvoiceCode = i.ayo_invoice_code
		WHERE rtrim(tmp.AreaCode) = @areacode AND ISNULL(tmp.AyoInvoiceCodeTrans,'') = ''
		PRINT 'INSERT INTO INVOICE LINK DONE'
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [iSMSBV1_SalesOrderInvoiceResult]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --INSERT INTO INVOICE PRODUCT
		PRINT 'INSERT INTO INVOICE PRODUCT'
			INSERT INTO InvoiceProduct(InvoiceProductId,InvoiceProduct_InvoiceId,InvoiceProduct_ProductConversionRuleId,InvoiceProductGrossAmountOrgCur,InvoiceProductGrossAmountDocCur,InvoiceProductGrossAmountBasCur,InvoiceProductGrossAmountSbsCur,InvoiceProductNetAmountDocCur,InvoiceProductNetAmountBasCur,InvoiceProductNetAmountSbsCur,InvoiceProductQuantity,InvoiceProductModUserId,InvoiceProductModDate,InvoiceProductDDMSiteId,InvoiceProductDDMBatch,InvoiceProductIsFreeItem)
			select 
			NEWID() InvoiceProductId, t.InvoiceId InvoiceProduct_InvoiceId,
			pr.ProductConversionRuleId InvoiceProduct_ProductConversionRuleId,
			sopr.net_amount InvoiceProductGrossAmountOrgCur,sopr.net_amount InvoiceProductGrossAmountDocCur,
			sopr.net_amount InvoiceProductGrossAmountBasCur,sopr.net_amount InvoiceProductGrossAmountSbsCur,
			sopr.net_amount InvoiceProductNetAmountDocCur,sopr.net_amount InvoiceProductNetAmountBasCur,sopr.net_amount InvoiceProductNetAmountSbsCur,
			sopr.quantity InvoiceProductQuantity,'EA8DA450-4564-4359-9D08-DCDB3591AD16' InvoiceProductModUserId, GETDATE() InvoiceProductModDate,
			ddm.SiteInfo_DDMSiteId InvoiceProductDDMSiteId, ddm.SiteInfoDDMBatch InvoiceProductDDMBatch,0 InvoiceProductIsFreeItem
			from [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] t with (nolock)
			INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceProductRaw] sopr on sopr.ayo_invoice_code = t.AyoInvoiceCode
			INNER JOIN Product p with (nolock) on p.productcode = sopr.product_code
			INNER JOIN ProductConversionRule pr with (nolock) ON p.ProductId = pr.ProductConversionRule_ProductId 
			CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
			WHERE rtrim(T.AreaCode) = @areacode AND ISNULL(T.AyoInvoiceCodeTrans,'') = ''
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [InvoiceProduct]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;
 
	BEGIN TRY --UPDATE MOVEMENT FROM SALES ORDER
		PRINT 'UPDATE MOVEMENT FROM SALES ORDER'
		UPDATE m 
		SET m.MovementStatus = issomr.movement_status,
			m.MovementModDate = GETDATE(), 
			m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
		FROM 
		Movement m 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor on issor.sales_order_id = m.Movement_SalesOrderId 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw issomr ON
		CASE 
			WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issomr.sales_order_code ELSE issomr.ayo_so_code  
		END = 
		CASE 
			WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code 
		END 
		where RIGHT(issor.area_code,3) = @areacode
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in UPDATE MOVEMENT FROM SALES ORDER: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --CALL SP INSERT ISMS PAYMENT TEMP
		PRINT 'CALL SP INSERT ISMS PAYMENT TEMP'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_ReceiptTemp] @Environment=@env
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP INSERT ISMS PAYMENT TEMP: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;
	
	BEGIN TRY --INSERT INTO PAYMENT
		PRINT 'INSERT INTO PAYMENT'
		INSERT INTO Receipt([ReceiptId], [ReceiptCode], [ReceiptDescription], [ReceiptDate], [ReceiptState], [ReceiptAmountDocCur], [ReceiptDocument_CurrencyId], [ReceiptAmountBasCur], [ReceiptBase_CurrencyId], [ReceiptAmountSbsCur], [ReceiptSndBase_CurrencyId], [ReceiptOutstandingAmountDocCur], [Receipt_ReceiptTypeId], [Receipt_BusnOperationSiteId], [Receipt_CustomerId], [Receipt_PaymentFormId], [Receipt_CancellationReasonId], [Receipt_BankId], [Receipt_BankBranchId], [ReceiptDueDate], [ReceiptBankAccount], [ReceiptReferenceNumber], [ReceiptLegalNumber], [ReceiptPosted], [ReceiptPrinted], [Receipt_ReconciliationItemId], [ReceiptModUserId], [ReceiptModDate], [ReceiptDDMSiteId], [ReceiptDDMBatch], [ReceiptConfirmationNumber], [Receipt_VisitId], [ReceiptCashLimitApprovalCode], [ReceiptCashLimitDifference], [ReceiptCollection])
		SELECT [ReceiptId], [ReceiptCode], [ReceiptDescription], [ReceiptDate], [ReceiptState], [ReceiptAmountDocCur], [ReceiptDocument_CurrencyId], [ReceiptAmountBasCur], [ReceiptBase_CurrencyId], [ReceiptAmountSbsCur], [ReceiptSndBase_CurrencyId], [ReceiptOutstandingAmountDocCur], [Receipt_ReceiptTypeId], [Receipt_BusnOperationSiteId], [Receipt_CustomerId], [Receipt_PaymentFormId], [Receipt_CancellationReasonId], [Receipt_BankId], [Receipt_BankBranchId], [ReceiptDueDate], [ReceiptBankAccount], [ReceiptReferenceNumber], [ReceiptLegalNumber], [ReceiptPosted], [ReceiptPrinted], [Receipt_ReconciliationItemId], [ReceiptModUserId], [ReceiptModDate], [ReceiptDDMSiteId], [ReceiptDDMBatch], [ReceiptConfirmationNumber], [Receipt_VisitId], [ReceiptCashLimitApprovalCode], [ReceiptCashLimitDifference], [ReceiptCollection]
		FROM [ISMSINTDB_ID].dbo.iSMSBV1_Receipt_iSMS r with (nolock)
		LEFT JOIN  [ISMSINTDB_ID].dbo.[iSMSBV1_PaymentResult] p on p.ayo_receipt_code = r.ayoreceiptcode
		WHERE ISNULL(p.receipt_code,'') = '' 
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [Receipt]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY--UPDATE COUNTER PAYMENT
		PRINT 'UPDATE CODE COUNTER PAYMENT'
		SET @MaxReceiptCode = (SELECT MAX(c.ReceiptCode) FROM ISMSINTDB_ID.dbo.iSMSBV1_Receipt_iSMS c 
		LEFT JOIN ISMSINTDB_ID.dbo.[iSMSBV1_PaymentResult] a on c.AyoReceiptCode = a.ayo_receipt_code where RIGHT(a.area_code,3) = @areacode)

		IF(ISNULL(@MaxReceiptCode,'')) <> ''
		BEGIN
		    DECLARE @Current_MaxReceiptCode INT = CONVERT(INT, RIGHT(@MaxReceiptCode,7));
			DECLARE @Master_MaxReceiptCode INT;
			SET @Master_MaxReceiptCode = (SELECT CodeNumberCounterCounter FROM dbo.CodeNumberCounter WHERE CodeNumberCounterCode='receipt');
			PRINT CONCAT('@Current_MaxReceiptCode:',@Current_MaxReceiptCode)
			PRINT CONCAT('@Master_MaxReceiptCode:',@Master_MaxReceiptCode)
			IF(@Current_MaxReceiptCode > @Master_MaxReceiptCode)
			BEGIN
				UPDATE dbo.CodeNumberCounter SET CodeNumberCounterCounter= RIGHT(@MaxReceiptCode,7),CodeNumberCounterModDate=getdate(),CodeNumberCounterModUserId='EA8DA450-4564-4359-9D08-DCDB3591AD16' 
				WHERE CodeNumberCounterCode='receipt';
				PRINT 'UPDATE CODE COUNTER SUCCESS'
			END
		END

	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in Update [Receipt]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	--BEGIN TRY --INSERT RECEIPT LOG
	--	PRINT INSERT RECEIPT LOG
	--	INSERT INTO ISMSINTDB_ID.dbo.AYO2ISMSInboundLogs (batchid,filename,ModuleName,escalation,TEXT,DATETIME)
	--	SELECT DISTINCT
	--END TRY
	--BEGIN CATCH
	--	-- Custom error message for the log table insert
	--	set @xx_err = 'Error in INSER LOGGER Receipt: ' + ERROR_MESSAGE(); 
	--	THROW 50000, @xx_err, 1;
	--END CATCH;

	BEGIN TRY --INSERT INTO LOG
		INSERT INTO [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentResult](receipt_id,[receipt_code], [receipt_date], [receipt_type], [is_payment_collection], [payment_form_code], [receipt_legal_number], [salesman_code], [salesman_name], [confirmation_no_block_customer], [customer_code], [sales_point_code], [area_code], [receipt_due_date], [receipt_reference_number], [receipt_amount], [status], [cancellation_reason], [ayo_receipt_code], [updated_at], [csv_filename], [file_sequence])
		select r.receiptid,r.receiptcode, p.[receipt_date], p.[receipt_type], p.[is_payment_collection], p.[payment_form_code], p.[receipt_legal_number], p.[salesman_code], p.[salesman_name], p.[confirmation_no_block_customer], p.[customer_code], p.[sales_point_code], p.[area_code], p.[receipt_due_date], p.[receipt_reference_number], p.[receipt_amount], p.[status], p.[cancellation_reason], p.[ayo_receipt_code], p.[updated_at], p.[csv_filename], p.[file_sequence]
		FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentRaw] p with (nolock)
		INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_Receipt_iSMS] r with (nolock) on p.ayo_receipt_code = r.ayoreceiptcode
		LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentResult] pr with (nolock) on pr.ayo_receipt_code = r.ayoreceiptcode
		where ISNULL(pr.receipt_code,'') =''

	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSER LOGGER Receipt: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	--BEGIN TRY --CALL SP INSERT ISMS SO RECEIPT INVOICE TEMP
	--	PRINT 'CALL SP INSERT ISMS SO RECEIPT INVOICE TEMP'
	--	exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_ReceiptInvoiceTemp] @Environment=@env
	--END TRY
	--BEGIN CATCH
 --       -- Custom error message for the log table insert
 --       set @so_err = 'Error in CALL SP sp_iSMSBV1_ReceiptInvoiceTemp: ' + ERROR_MESSAGE();
 --       THROW 50000, @so_err, 1;
 --   END CATCH;

	BEGIN TRY --INSERT INTO RECEIPT INVOICE 
		PRINT 'INSERT INTO RECEIPT INVOICE '
		INSERT INTO ReceiptInvoice([ReceiptInvoiceId], [ReceiptInvoice_ReceiptId], [ReceiptInvoice_InvoiceId], [ReceiptInvoiceInvoiceAmountDocCur], [ReceiptInvoiceAllocationAmountBasCur], [ReceiptInvoiceAllocationAmountSbsCur], [ReceiptInvoicePosted], [ReceiptInvoiceModUserId], [ReceiptInvoiceModDate], [ReceiptInvoiceDDMSiteId], [ReceiptInvoiceDDMBatch])
		SELECT ris.[ReceiptInvoiceId], ris.[ReceiptInvoice_ReceiptId], ris.[ReceiptInvoice_InvoiceId], ris.[ReceiptInvoiceInvoiceAmountDocCur], ris.[ReceiptInvoiceAllocationAmountBasCur], ris.[ReceiptInvoiceAllocationAmountSbsCur], ris.[ReceiptInvoicePosted], ris.[ReceiptInvoiceModUserId], ris.[ReceiptInvoiceModDate], ris.[ReceiptInvoiceDDMSiteId], ris.[ReceiptInvoiceDDMBatch]
		FROM [ISMSINTDB_ID].dbo.iSMSBV1_ReceiptInvoice_iSMS ris with (nolock)
		LEFT JOIN ReceiptInvoice ri on ri.ReceiptInvoice_ReceiptId = ris.ReceiptInvoice_ReceiptId AND ri.ReceiptInvoice_InvoiceId = ris.ReceiptInvoice_InvoiceId
		LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_InvoicePaymentResult] ir with (nolock) on ir.ayo_invoice_code =ris.AyoInvoiceCode AND ir.receipt_code = ris.AyoReceiptCode
		where ISNULL(ri.ReceiptInvoiceDDMBatch ,'') ='' AND ISNULL(ir.invoice_code,'') ='' AND ris.AreaCode = @areacode
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP INSERT ISMS SO RECEIPT INVOICE: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --UPDATE CANCEL MOVEMENT
		PRINT 'UPDATE CANCEL MOVEMENT'
		UPDATE m 
		SET m.MovementStatus = issomr.movement_status,
			m.Movement_CancellationReasonId = c.CancellationReasonId,
			m.MovementModDate = GETDATE(), 
			m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
		FROM 
		Movement m 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor on issor.sales_order_id = m.Movement_SalesOrderId 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw issomr ON
		CASE 
			WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issomr.sales_order_code ELSE issomr.ayo_so_code  
		END = 
		CASE 
			WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code 
		END
		LEFT JOIN CancellationReason c ON RTRIM(c.CancellationReasonDescription)  = issomr.cancellation_reason 
		where RIGHT(issor.area_code,3) = @areacode AND issomr.movement_status ='X'
		PRINT 'UPDATE CANCEL MOVEMENT DONE'
	END TRY
	BEGIN CATCH
    -- Custom error message for the log table insert
		set @so_err = 'Error UPDATE CANCEL MOVEMENT: ' + ERROR_MESSAGE();
		THROW 50000, @so_err, 1;
    END CATCH;

	/*Update SO/INVOICE/MOVEMENT*/
	BEGIN TRY --UPDATE APPROVAL STATUS A/R
		BEGIN --UPDATE SALES ORDER STATUS=A
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=A'
			UPDATE so 
			SET so.SalesOrderStatus ='E', so.SalesOrderModDate =GETDATE(), so.SalesOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			FROM SalesOrder so  
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b ON so.SalesOrderId = b.sales_order_id 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor on 
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.sales_order_code  
			END =
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN b.sales_order_code ELSE b.ayo_so_code 
			END
			WHERE RIGHT(b.area_code,3) = @areacode and issor.approval_status ='A' 
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=A DONE'
		END

		BEGIN --UPDATE INVOICE STATUS=A
			PRINT 'UPDATE INVOICE APPROCAL STATUS=A'
			UPDATE i 
			 SET i.InvoiceStatus = 'E', i.InvoiceModDate =GETDATE(), i.InvoiceModUserId = '512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM Invoice i 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult issoir on issoir.invoice_id = i.InvoiceId 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor ON
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code 
			END = 
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issoir.sales_order_code ELSE issoir.ayo_so_code 
			END
			WHERE RIGHT(issor.area_code,3) =@areacode and issor.approval_status ='A'
			PRINT 'UPDATE INVOICE APPROCAL STATUS=A DONE'
		END

		BEGIN --UPDATE MOVEMENT STATUS=A
			UPDATE m 
			SET m.MovementStatus = 'E',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM 
			Movement m 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor on issor.sales_order_id = m.Movement_SalesOrderId 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issomr ON
			CASE 
				WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issomr.sales_order_code ELSE issomr.ayo_so_code  
			END = 
			CASE 
				WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code 
			END
			where RIGHT(issor.area_code,3) = @areacode AND issomr.approval_status ='A'
		END
		

		BEGIN --UPDATE SALES ORDER STATUS=R
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=R'
			UPDATE so 
			SET so.SalesOrderStatus ='X', so.SalesOrderModDate =GETDATE(), so.SalesOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			FROM SalesOrder so  
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b ON so.SalesOrderId = b.sales_order_id 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor on 
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.sales_order_code  
			END =
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN b.sales_order_code ELSE b.ayo_so_code 
			END
			WHERE RIGHT(b.area_code,3) = @areacode and issor.approval_status ='R' 
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=R DONE'
		END

		BEGIN --UPDATE INVOICE STATUS=R
			PRINT 'UPDATE INVOICE APPROCAL STATUS=R'
			UPDATE i 
			 SET i.InvoiceStatus = 'X', i.InvoiceModDate =GETDATE(), i.InvoiceModUserId = '512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM Invoice i 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult issoir on issoir.invoice_id = i.InvoiceId 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor ON
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code 
			END = 
			CASE 
				WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issoir.sales_order_code ELSE issoir.ayo_so_code 
			END
			WHERE RIGHT(issor.area_code,3) =@areacode and issor.approval_status ='R'
			PRINT 'UPDATE INVOICE APPROCAL STATUS=R DONE'
		END

		BEGIN --UPDATE MOVEMENT STATUS=A
			UPDATE m 
			SET m.MovementStatus = 'X',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM 
			Movement m 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor on issor.sales_order_id = m.Movement_SalesOrderId 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issomr ON
			CASE 
				WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issomr.sales_order_code ELSE issomr.ayo_so_code  
			END = 
			CASE 
				WHEN ISNULL(issomr.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code 
			END
			where RIGHT(issor.area_code,3) = @areacode AND issomr.approval_status ='R'
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in UPDATE APPROVAL STATUS A/R: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --CALL SP sp_iSMSBV1_PurchaseOrderTemp
		PRINT 'CALL SP sp_iSMSBV1_PurchaseOrderTemp'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_PurchaseOrderTemp] @Environment=@env
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP sp_iSMSBV1_PurchaseOrderTemp: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY -- NO 2: INSERT INTO PURCHASE ORDER
		PRINT 'INSERT INTO PURCHASE ORDER'
			INSERT INTO dbo.PurchaseOrder([PurchaseOrderId], [PurchaseOrderCode], [PurchaseOrderOrderDate], [PurchaseOrderReferenceNumber], [PurchaseOrderDeliveryType], [PurchaseOrderDeliveryDate], [PurchaseOrder_PurchaseTypeId], [PurchaseOrderOrder_CustomerId], [PurchaseOrderDelivery_CustomerId], [PurchaseOredrBilling_CustomerId], [PurchaseOrderPaying_CustomerId], [PurchaseOrder_BusinessOperationSiteId], [PurchaseOrder_MovementTypeId], [PurchaseOrder_CancellationReasonId], [PurchaseOrder_ReasonId], [PurchaseOrderDiscountFor], [PurchaseOrderPriceListFor], [PurchaseOrderDocumentCurrencyForm], [PurchaseOrderLicenseForm], [PurchaseOrderBlockCustomerFrom], [PurchaseOrderCreditLimitFrom], [PurchaseOrderAllPriceCategory], [PurchaseOrderOriginal_CurrencyId], [PurchaseOrderDocument_CurrencyId], [PurchaseOrderBase_CurrencyId], [PurchaseOrderSndBase_CurrencyId], [PurchaseOrder_PriceListId], [PurchaseOrderNetAmountDocCur], [PurchaseOrderNetAmountBasCur], [PurchaseOrderNetAmountSbsCur], [PurchaseOrder_ContactId], [PurchaseOrder_VisitId], [PurchaseOrderStatus], [PurchaseOrderModUserId], [PurchaseOrderModDate], [PurchaseOrderDDMSiteId], [PurchaseOrderDDMBatch], [PurchaseOrderDSDRevision])
			SELECT DISTINCT [PurchaseOrderId], [PurchaseOrderCode], [PurchaseOrderOrderDate], [PurchaseOrderReferenceNumber], [PurchaseOrderDeliveryType], [PurchaseOrderDeliveryDate], [PurchaseOrder_PurchaseTypeId], [PurchaseOrderOrder_CustomerId], [PurchaseOrderDelivery_CustomerId], [PurchaseOredrBilling_CustomerId], [PurchaseOrderPaying_CustomerId], [PurchaseOrder_BusinessOperationSiteId], [PurchaseOrder_MovementTypeId], [PurchaseOrder_CancellationReasonId], [PurchaseOrder_ReasonId], [PurchaseOrderDiscountFor], [PurchaseOrderPriceListFor], [PurchaseOrderDocumentCurrencyForm], [PurchaseOrderLicenseForm], [PurchaseOrderBlockCustomerFrom], [PurchaseOrderCreditLimitFrom], [PurchaseOrderAllPriceCategory], [PurchaseOrderOriginal_CurrencyId], [PurchaseOrderDocument_CurrencyId], [PurchaseOrderBase_CurrencyId], [PurchaseOrderSndBase_CurrencyId], [PurchaseOrder_PriceListId], [PurchaseOrderNetAmountDocCur], [PurchaseOrderNetAmountBasCur], [PurchaseOrderNetAmountSbsCur], [PurchaseOrder_ContactId], [PurchaseOrder_VisitId], [PurchaseOrderStatus], [PurchaseOrderModUserId], [PurchaseOrderModDate], [PurchaseOrderDDMSiteId], [PurchaseOrderDDMBatch], [PurchaseOrderDSDRevision]
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WITH (NOLOCK)
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult b WITH (NOLOCK) on a.ayo_po_code = b.ayo_po_code
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS c WITH (NOLOCK) on c.AyoPOCode = a.ayo_po_code
			WHERE ISNULL(b.ayo_po_code,'') = '' AND ISNULL(c.PurchaseOrderCode,'') <> ''
			AND RIGHT(a.area_code,3)= @areacode AND a.status = 'C'
		PRINT 'INSERT INTO PURCHASE ORDER DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err  = 'Error in logic insert into purchase order: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --Update Counter PO
		PRINT 'Update Counter PO'
		declare @po_number_master int
		declare @po_number_trans int

		SELECT @po_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'PURCHASEORDER'
		SELECT @po_number_trans=RIGHT(MAX(purchaseordercode),7) from PurchaseOrder WITH (ROWLOCK)
		IF(@po_number_trans > @po_number_master)
		BEGIN
			PRINT concat('UPDATE PO COUNTER:',@po_number_master,'-->',@po_number_trans);
			UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@po_number_trans WHERE CodeNumberCounterCode = 'PURCHASEORDER'
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Counter PO: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --Insert Log Trans PO
		PRINT 'Insert Log Trans PO'
		INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult([purchase_order_id], [purchase_order_code], [salesman_code], [salesman_name], [bppb_number], [purchase_type], [customer_code], [sales_point_code], [area_code], [purchase_order_date], [pickup_date], [price_list_code], [status], [cancellation_reason], [approval_status], [ayo_po_code], [updated_at], [csv_filename], [file_sequence])
		SELECT c.[purchaseorderid], c.[purchaseordercode], a.[salesman_code], a.[salesman_name], a.[bppb_number], a.[purchase_type], a.[customer_code], a.[sales_point_code], a.[area_code], a.[purchase_order_date], a.[pickup_date], a.[price_list_code], a.[status], a.[cancellation_reason], a.[approval_status], a.[ayo_po_code], a.[updated_at], a.[csv_filename], a.[file_sequence]
		FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw a
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult b WITH (NOLOCK) on a.ayo_po_code = b.ayo_po_code
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS c WITH (NOLOCK) on c.AyoPOCode = a.ayo_po_code
		WHERE ISNULL(b.ayo_po_code,'') = '' AND ISNULL(c.PurchaseOrderCode,'') <> '';
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Counter PO: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --Insert PO PRODUCT
		PRINT 'Insert PO PRODUCT'
		INSERT INTO PurchaseOrderProduct (PurchaseOrderProductId, PurchaseOrderProductGrossAmountOrgCur,
        PurchaseOrderProductGrossAmountDocCur,
        PurchaseOrderProductGrossAmountBasCur,
        PurchaseOrderProductGrossAmountSbsCur,
        PurchaseOrderProductNetAmountOrgCur,
        PurchaseOrderProductNetAmountDocCur,
        PurchaseOrderProductNetAmountBasCur,
        PurchaseOrderProductNetAmountSbsCur,
        PurchaseOrderProductQuantity, PurchaseOrderProductRemainingQuantity,
        PurchaseOrderProduct_PurchaseOrderProductId,
        PurchaseOrderProduct_PurchaseOrderId,
        PurchaseOrderProduct_ProductConversionRuleId,
        PurchaseOrderProductModUserId,
        PurchaseOrderProductModDate, PurchaseOrderProductDDMSiteId,
        PurchaseOrderProductDDMBatch)
		SELECT
		DISTINCT
		NEWID() AS PurchaseOrderProductId,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductGrossAmountOrgCur,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductGrossAmountDocCur,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductGrossAmountBasCur,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductGrossAmountSbsCur,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductNetAmountOrgCur,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductNetAmountDocCur,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductNetAmountBasCur,
		pp.PricelistProductPrice * ispopr.price AS PurchaseOrderProductNetAmountSbsCur,
		ispopr.quantity AS PurchaseOrderProductQuantity,
		ispopr.quantity AS PurchaseOrderProductRemainingQuantity,
		NULL AS PurchaseOrderProduct_PurchaseOrderProductId,
		po_isms.PurchaseOrderId AS PurchaseOrderProduct_PurchaseOrderId,
		pr.ProductConversionRuleId AS PurchaseOrderProduct_ProductConversionRuleId,
		'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS PurchaseOrderProductModUserId,
		GETDATE() AS PurchaseOrderProductModDate,
		po_isms.PurchaseOrderDDMSiteId AS PurchaseOrderProductDDMSiteId,
		po_isms.PurchaseOrderDDMBatch AS PurchaseOrderProductDDMBatch
	FROM
		[ISMSINTDB_ID].dbo.iSMSBV1_PurchaseOrderResult ispor 
		INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_PurchaseOrderRaw ispor2 on ispor.ayo_po_code = ispor2.ayo_po_code 
		--INNER JOIN PurchaseOrder po on po.PurchaseOrderCode = ispor.purchase_order_code 
		INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderProductRaw ispopr on ispopr.ayo_po_code = ispor2.ayo_po_code 
		INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrder_iSMS po_isms On po_isms.PurchaseOrderCode = ispor.purchase_order_code 
		LEFT JOIN PurchaseOrderProduct pop on pop.PurchaseOrderProduct_PurchaseOrderId = po_isms.PurchaseOrderId 
		INNER JOIN Product p with (nolock) on p.productcode = ispopr.product_code 
		INNER JOIN ProductConversionRule pr with (nolock) ON p.ProductId = pr.ProductConversionRule_ProductId 
		INNER JOIN UnitOfMeasure UOM with (nolock) ON pr.ProductConversionRule_UnitOfMeasureId = UOM.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
		LEFT JOIN PriceListProduct pp with (nolock) ON pr.ProductConversionRuleId = pp.PriceListProduct_ProductConversionRuleId AND pp.PriceListProduct_PriceListId = po_isms.PurchaseOrder_PriceListId 
		WHERE RIGHT(ispor.area_code,3) = @areacode AND pop.PurchaseOrderProductId IS NULL 
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Counter PO: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --UPDATE CREDIT LIMIT
		UPDATE customer
        SET CustomerAvailableCreditNote = CustomerAvailableCreditNote - PurchaseOrderNetAmountDocCur
        FROM customer
        INNER JOIN purchaseOrder
          ON purchaseOrder.PurchaseOrderOrder_CustomerId = customer.customerid
        WHERE purchaseOrder.purchaseorderId = (
			select distinct pr.PurchaseOrderId FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrder_iSMS pr 
			INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderResult r on pr.AyoPOCode = r.ayo_po_code
			WHERE right(r.area_code,3) = @areacode
		)
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Counter PO: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --CALL SP sp_iSMSBV1_PurchaseOrderCreditNoteTemp
		PRINT 'CALL SP sp_iSMSBV1_PurchaseOrderCreditNoteTemp'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_PurchaseOrderCreditNoteTemp] @Environment=@env
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP sp_iSMSBV1_PurchaseOrderCreditNoteTemp: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO CREDIT NOTE
		PRINT 'INSERT INTO CREDIT NOTE'
		INSERT INTO CreditNote([CreditNoteId], [CreditNoteCode], [CreditNoteIssueDate], [CreditNoteLegalNumber], [CreditNote_PurchaseOrderId], [CreditNote_BusnOperationSiteId], [CreditNoteDocumentCurrency_CurrencyId], [CreditNoteNetAmountDocCur], [CreditNoteOutStandingAmountDocCur], [CreditNoteBaseCurrency_CurrencyId], [CreditNoteNetAmountBasCur], [CreditNoteOriginal_CurrencyId], [CreditNoteSecondaryBase_CurrencyId], [CreditNoteNetAmountSbsCur], [CreditNote_PurchaseTypeId], [CreditNoteBilling_CustomerId], [CreditNotePaying_CustomerId], [CreditNote_PriceListId], [CreditNotePosted], [CreditNotePrinted], [CreditNote_CancellationReasonId], [CreditNotePurchaseOrderCopy], [CreditNoteAutoNumber], [CreditNoteSkipLegalNumber], [CreditNotePrefixCounter], [CreditNotePositionSpecificCounter], [CreditNoteDueDate], [CreditNoteStatus], [CreditNoteModUserId], [CreditNoteModDate], [CreditNoteDDMSiteId], [CreditNoteDDMBatch], [CreditNoteCustomerInvoiceNumber], [CreditNoteCustomerInvoiceTaxNumber], [CreditNoteCustomerNotaReturnNumber], [CreditNoteCustomerIsPKP], [CreditNoteCustomerIsBuyBack], [CreditNoteCustomerNotaReturnTaxNumber])
		SELECT [CreditNoteId], [CreditNoteCode], [CreditNoteIssueDate], [CreditNoteLegalNumber], [CreditNote_PurchaseOrderId], [CreditNote_BusnOperationSiteId], [CreditNoteDocumentCurrency_CurrencyId], [CreditNoteNetAmountDocCur], [CreditNoteOutStandingAmountDocCur], [CreditNoteBaseCurrency_CurrencyId], [CreditNoteNetAmountBasCur], [CreditNoteOriginal_CurrencyId], [CreditNoteSecondaryBase_CurrencyId], [CreditNoteNetAmountSbsCur], [CreditNote_PurchaseTypeId], [CreditNoteBilling_CustomerId], [CreditNotePaying_CustomerId], [CreditNote_PriceListId], [CreditNotePosted], [CreditNotePrinted], [CreditNote_CancellationReasonId], [CreditNotePurchaseOrderCopy], [CreditNoteAutoNumber], [CreditNoteSkipLegalNumber], [CreditNotePrefixCounter], [CreditNotePositionSpecificCounter], [CreditNoteDueDate], [CreditNoteStatus], [CreditNoteModUserId], [CreditNoteModDate], [CreditNoteDDMSiteId], [CreditNoteDDMBatch], [CreditNoteCustomerInvoiceNumber], [CreditNoteCustomerInvoiceTaxNumber], [CreditNoteCustomeraReturnNumber], [CreditNoteCustomerIsPKP], [CreditNoteCustomerIsBuyBack], [CreditNoteCustomeraReturnTaxNumber]
		FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS sms 
		WHERE sms.areacode= @areacode and sms.AyoCreditNoteLog is null
		PRINT 'INSERT INTO CREDIT NOTE DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in INSERT INTO CREDIT NOTE: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO CREDIT NOTE LOG TRANS
		PRINT 'INSERT INTO CREDIT NOTE LOG TRANS'
		INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult([credit_note_id], [credit_note_code], [purchase_order_code], [customer_code], [credit_note_legal_number], [credit_note_issue_date], [credit_note_status], [cancellation_reason], [ayo_po_code], [ayo_credit_note_code], [updated_at], [csv_filename], [file_sequence], [area_code])
		select isms.CreditNoteId credit_note_id,isms.CreditNoteCode credit_note_code,ispor.purchase_order_code [purchase_order_code], ispocnr.[customer_code], [credit_note_legal_number], [credit_note_issue_date], [credit_note_status], ispocnr.[cancellation_reason], ispocnr.[ayo_po_code], ispocnr.[ayo_credit_note_code], ispocnr.[updated_at], ispocnr.[csv_filename], ispocnr.[file_sequence], isms.areacode
		from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw ispocnr 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS isms on isms.AyoCreditNoteCode  = ispocnr.ayo_credit_note_code 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult ispor on ispor.ayo_po_code = ispocnr.ayo_po_code 
		WHERE isms.AreaCode = @areacode AND isms.AyoCreditNoteLog IS NULL
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in INSERT INTO CREDIT NOTE: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --Update Counter CREDITNOTE
		PRINT 'Update Counter CREDITNOTE'
		declare @cn_number_master int
		declare @cn_number_trans int

		SELECT @cn_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'CREDITNOTE'
		SELECT @cn_number_trans=RIGHT(MAX(CreditNoteCode),7) from CreditNote WITH (ROWLOCK) 
		PRINT CONCAT(@cn_number_master,'=>',@cn_number_trans)
		IF(@cn_number_trans > @cn_number_master)
		BEGIN
			PRINT concat('UPDATE CREDIT NOTE COUNTER:',@cn_number_master,'-->',@cn_number_trans);
			--UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@cn_number_trans WHERE CodeNumberCounterCode = 'CREDITNOTE'
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Counter PO: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --Update Credit Limit
		PRINT 'Update Credit Limit'
		UPDATE customer
        SET CustomerAvailableCreditNote = CustomerAvailableCreditNote - PurchaseOrder.PurchaseOrderNetAmountDocCur
        FROM customer
        INNER JOIN PurchaseOrder ON PurchaseOrderOrder_CustomerId = customer.customerid
        INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS sms  ON PurchaseOrder.PurchaseOrderId = sms.CreditNote_PurchaseOrderId
		where sms.AreaCode = @areacode AND sms.AyoCreditNoteLog IS NULL
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Update Credit Limit: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --LOG INSERT CREDIT NOT
		PRINT 'LOG INSERT CREDIT NOT'
		INSERT INTO CreditnoteStatusLog (CreditNoteStatusLogId, CreditNoteStatusLogStatus,
        CreditNoteStatusLog_CreditNoteId,
        CreditNoteStatusLogModUserId, CreditNoteStatusLogModDate,
        CreditNoteStatusLogDDMSiteId, CreditNoteStatusLogDDMBatch)
		SELECT NEWID() AS CreditnoteStatusLogId, *
		FROM (
			SELECT DISTINCT STATUS.STATE AS CreditNoteStatusLogStatus, Creditnote.CreditnoteID AS CreditNoteStatusLog_CreditnoteID, 'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS CreditnoteStatusLogModUserId, STATUS.ModDate AS CreditNoteStatusLogModDate, Creditnote.CreditNoteDDMSiteId, creditnote.CreditNoteDDMBatch
			FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS sms
			INNER JOIN creditnote ON sms.CreditNote_PurchaseOrderId = creditnote.CreditNote_PurchaseOrderId
			CROSS JOIN (
				SELECT 'O' STATE, GETDATE() ModDate
				UNION
				SELECT 'I', DATEADD(s, 1, GETDATE()) ModDate
				) STATUS
				Where sms.AreaCode = @areacode AND sms.AyoCreditNoteCode IS NULL
			) x
		
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in LOG INSERT CREDIT NOTE: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	--BEGIN TRY --INSERT CREDIT NOTE PRODUCT
	--	PRINT 'INSERT CREDIT NOTE PRODUCT'
	--	INSERT INTO CreditNoteProduct(CreditNoteProductId,CreditNoteProduct_CreditNoteId,CreditNoteProduct_ProductConversionRuleId,CreditNoteProductGrossAmountOrgCur,CreditNoteProductGrossAmountDocCur,CreditNoteProductGrossAmountBasCur,CreditNoteProductGrossAmountSbsCur,
	--	CreditNoteProductNetAmountDocCur,CreditNoteProductNetAmountBasCur,CreditNoteProductNetAmountSbsCur,CreditNoteProductQuantity,CreditNoteProduct_CreditNoteProductId,CreditNoteProductNetAmountOrgCur,
	--	CreditNoteProductRemainingQuantity,CreditNoteProductModUserId,CreditNoteProductModDate,CreditNoteProductDDMSiteId,CreditNoteProductDDMBatch)
	--	SELECT NEWid() CreditNoteProductId,CreditNoteProduct_CreditNoteId,CreditNoteProduct_ProductConversionRuleId,CreditNoteProductGrossAmountOrgCur,CreditNoteProductGrossAmountDocCur,CreditNoteProductGrossAmountBasCur,CreditNoteProductGrossAmountSbsCur,
	--	CreditNoteProductNetAmountDocCur,CreditNoteProductNetAmountBasCur,CreditNoteProductNetAmountSbsCur,CreditNoteProductQuantity,CreditNoteProduct_CreditNoteProductId,CreditNoteProductNetAmountOrgCur,
	--	CreditNoteProductRemainingQuantity,CreditNoteProductModUserId,CreditNoteProductModDate,CreditNoteProductDDMSiteId,CreditNoteProductDDMBatch
	--	FROM (
	--		SELECT 
	--	DISTINCT 
	--	cnr.credit_note_id CreditNoteProduct_CreditNoteId,
	--	pcr.ProductConversionRuleId  CreditNoteProduct_ProductConversionRuleId,
	--	(cnp.quantity*plp.PriceListProductPrice) CreditNoteProductGrossAmountOrgCur,
	--	(cnp.quantity*plp.PriceListProductPrice) CreditNoteProductGrossAmountDocCur,
	--	(cnp.quantity*plp.PriceListProductPrice) CreditNoteProductGrossAmountBasCur,
	--	(cnp.quantity*plp.PriceListProductPrice) CreditNoteProductGrossAmountSbsCur,
	--	(cnp.quantity*cnp.price)  CreditNoteProductNetAmountDocCur,
	--	(cnp.quantity*cnp.price) CreditNoteProductNetAmountBasCur,
	--	(cnp.quantity*cnp.price) CreditNoteProductNetAmountSbsCur,
	--	cnp.quantity CreditNoteProductQuantity,
	--	NULL CreditNoteProduct_CreditNoteProductId,
	--	(cnp.quantity*cnp.price) CreditNoteProductNetAmountOrgCur,
	--	cnp.quantity CreditNoteProductRemainingQuantity,
	--	'EA8DA450-4564-4359-9D08-DCDB3591AD16' CreditNoteProductModUserId,
	--	GETDATE() CreditNoteProductModDate,
	--	ddm.SiteInfo_DDMSiteId CreditNoteProductDDMSiteId,
	--	ddm.SiteInfoDDMBatch CreditNoteProductDDMBatch,
	--	RIGHT(cnr.area_code,3) AreaCode
	--	FROM 
	--		ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteProductRaw cnp with (nolock)
	--	INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult cnr with (nolock) on 
	--		case 
	--			when isnull(cnp.credit_note_code,'') <> '' THEN cnp.credit_note_code else cnp.ayo_credit_note_code
	--		end = 
	--		case 
	--			when isnull(cnp.credit_note_code,'') <> '' THEN cnr.credit_note_code else cnr.ayo_credit_note_code
	--		end
	--	INNER JOIN PurchaseOrder po WITH (NOLOCK) on po.PurchaseOrderCode = cnr.purchase_order_code	
	--	INNER JOIN Product p WITH (NOLOCK) on p.ProductCode = cnp.product_code
	--	INNER JOIN ProductConversionRule pcr WITH (NOLOCK) ON pcr.ProductConversionRule_ProductId  = p.ProductId 
	--	INNER JOIN UnitOfMeasure uom with (nolock) ON pcr.ProductConversionRule_UnitOfMeasureId = uom.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
	--	INNER JOIN PriceListProduct plp on plp.PriceListProduct_PriceListId = po.PurchaseOrder_PriceListId 
	--		AND plp.PriceListProduct_ProductConversionRuleId  = pcr.ProductConversionRuleId 
	--	INNER JOIN dbo.SiteInfo ddm ON RIGHT(SiteInfoDDMSiteDescription,3) =@areacode
	--	) as tbl where tbl.AreaCode=@areacode

	--END TRY
	--BEGIN CATCH
 --       -- Custom error message for the log table insert
 --       set @so_err = 'Error in LOG INSERT CREDIT NOTE PRODUCT: ' + ERROR_MESSAGE();
 --       THROW 50000, @so_err, 1;
 --   END CATCH;

	BEGIN TRY -- INSERT INTO CREDIT NOTE INVOICE
		PRINT 'INSERT INTO CREDIT NOTE INVOICE'
		INSERT INTO CreditNoteInvoice(CreditNoteInvoiceId,[CreditNoteInvoice_CreditNoteId],[CreditNoteInvoice_InvoiceId],[CreditNoteInvoiceAmountDocCur],[CreditNoteInvoiceAllocationAmountBasCur],
		[CreditNoteInvoiceAllocationAmountSbsCur],[CreditNoteInvoiceModUserId],[CreditNoteInvoiceModDate],[CreditNoteInvoiceDDMSiteId],[CreditNoteInvoiceDDMBatch])
		Select NEWID() CreditNoteInvoiceId, tblx.* FROM (
			SELECT 
			DISTINCT 
			ispocnr.credit_note_id [CreditNoteInvoice_CreditNoteId], 
			issoir.invoice_id  [CreditNoteInvoice_InvoiceId], 
			isicnr.allocated_amount [CreditNoteInvoiceAmountDocCur], 
			isicnr.allocated_amount [CreditNoteInvoiceAllocationAmountBasCur], 
			isicnr.allocated_amount [CreditNoteInvoiceAllocationAmountSbsCur], 
			'EA8DA450-4564-4359-9D08-DCDB3591AD16' [CreditNoteInvoiceModUserId], 
			GETDATE() [CreditNoteInvoiceModDate], 
			ddm.SiteInfo_DDMSiteId [CreditNoteInvoiceDDMSiteId], 
			ddm.SiteInfoDDMBatch [CreditNoteInvoiceDDMBatch]
			FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult issoir ON 
			CASE 
				WHEN ISNULL(isicnr.invoice_code,'') <> '' THEN isicnr.invoice_code ELSE isicnr.ayo_invoice_code  
			END = 
			CASE 
				WHEN ISNULL(isicnr.invoice_code,'') <> '' THEN issoir.invoice_code ELSE issoir.ayo_invoice_code 
			END
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult ispocnr ON
			CASE 
				WHEN ISNULL(isicnr.credit_note_code,'') <> '' THEN isicnr.credit_note_code ELSE isicnr.ayo_credit_note_code  
			END =
			CASE 
				WHEN ISNULL(isicnr.credit_note_code,'') <> '' THEN ispocnr.credit_note_code ELSE ispocnr.ayo_credit_note_code 
			END
			INNER JOIN dbo.SiteInfo ddm ON RIGHT(SiteInfoDDMSiteDescription,3) = @areacode
			WHERE RIGHT(ispocnr.area_code,3) = @areacode
		) AS tblx

		PRINT 'INSERT INTO CREDIT NOTE INVOICE DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in LOG INSERT CREDIT NOTE INVOICE: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO INVOICE LOG
		PRINT 'INSERT INTO INVOICE LOG'
		INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteResult ([area_code], [invoice_code], [credit_note_code], [allocated_amount], [ayo_invoice_code], [ayo_credit_note_code], [updated_at], [csv_filename], [file_sequence])
		SELECT ispocnr.[area_code], isicnr.[invoice_code], isicnr.[credit_note_code], isicnr.[allocated_amount], isicnr.[ayo_invoice_code], isicnr.[ayo_credit_note_code], isicnr.[updated_at], isicnr.[csv_filename], isicnr.[file_sequence]
		FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult issoir ON 
		CASE 
			WHEN ISNULL(isicnr.invoice_code,'') <> '' THEN isicnr.invoice_code ELSE isicnr.ayo_invoice_code  
		END = 
		CASE 
			WHEN ISNULL(isicnr.invoice_code,'') <> '' THEN issoir.invoice_code ELSE issoir.ayo_invoice_code 
		END
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult ispocnr ON
		CASE 
			WHEN ISNULL(isicnr.credit_note_code,'') <> '' THEN isicnr.credit_note_code ELSE isicnr.ayo_credit_note_code  
		END =
		CASE 
			WHEN ISNULL(isicnr.credit_note_code,'') <> '' THEN ispocnr.credit_note_code ELSE ispocnr.ayo_credit_note_code 
		END
		INNER JOIN dbo.SiteInfo ddm ON RIGHT(SiteInfoDDMSiteDescription,3) = @areacode
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteResult rr ON rr.invoice_code = issoir.invoice_code 
		AND rr.credit_note_code = ispocnr.credit_note_code 
		WHERE RIGHT(ispocnr.area_code,3) = @areacode AND ISNULL(rr.invoice_code,'') =''
		PRINT 'INSERT INTO INVOICE LOG DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in INSERT INVOICE LOG: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

COMMIT TRANSACTION;
END TRY
BEGIN CATCH

	DECLARE @ErrorMessage NVARCHAR(4000);
	DECLARE @ErrorSeverity INT;
	DECLARE @ErrorState INT;
	DECLARE @ErrorLine INT;

	SET @ErrorMessage = ERROR_MESSAGE();
	SET @ErrorSeverity = ERROR_SEVERITY();
	SET @ErrorState = ERROR_STATE();
	SET @ErrorLine = ERROR_LINE();

	insert into @ErrorLog([file_name],exec_start,exec_end,msg) values(@filename,@start_job,GETDATE(),@ErrorMessage);

	IF @@TRANCOUNT > 0
	BEGIN
		PRINT 'ROLLBACK TRANSACTION'
		print @ErrorMessage
		ROLLBACK TRANSACTION;
	END;
 
END CATCH;
select * from @ErrorLog