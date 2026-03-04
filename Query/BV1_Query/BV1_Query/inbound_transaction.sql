USE 
DECLARE @areacode varchar(3) = 'TTE';
DECLARE @dbname varchar(50) = 'SMSINDONESIA_TTE_DEV';
DECLARE @filename varchar(40) = '$$FILE_NAME$$';
DECLARE @MaxSalesOrderCode nvarchar(10)

DECLARE @query_tmp_so VARCHAR(MAX);
DECLARE @query_tmp_so_update VARCHAR(MAX);
DECLARE @query_tmp_counter VARCHAR(MAX);
DECLARE @query_tmp_log VARCHAR(MAX);

DECLARE @query_tmp VARCHAR(MAX);
DECLARE @query_tmp1 VARCHAR(MAX);

DECLARE @query_tmp2 VARCHAR(MAX);
DECLARE @query_tmp3 VARCHAR(MAX);
DECLARE @query_tmp4 VARCHAR(MAX);

DECLARE @currDDMSite UNIQUEIDENTIFIER = (SELECT SiteInfo_DDMSiteId	FROM SiteInfo)	
DECLARE @currDDMBatch INT = (SELECT SiteInfoDDMBatch FROM SiteInfo)

DECLARE @start_job DATETIME = getdate();
DECLARE @end_job DATETIME

DECLARE @ErrorLog TABLE (
    [file_name] [varchar](40),
	exec_start datetime,
	exec_end datetime,
	msg varchar(max)
);
 
BEGIN TRY --INSERT INTO OTHER ACTION
BEGIN TRANSACTION;
	BEGIN TRY--INSERT INTO SALES ORDER
		PRINT 'INSERT INTO SALES ORDER'
		--iSMSBV1_SalesOrderRaw dari csv
		--iSMSBV1_SalesOrderResult jika sukses insert
		SET @query_tmp_so = '
			INSERT INTO dbo.SalesOrder(SalesOrderId,SalesOrderCode ,SalesOrder_BusnOperationSiteId ,SalesOrder_CustomerId ,SalesOrderDelivery_CustomerId ,SalesOrderBilling_CustomerId ,SalesOrderPaying_CustomerId ,SalesOrder_SalesTypeId ,SalesOrder_MovementTypeId ,SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate ,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,SalesOrder_PriceListId ,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,SalesOrderStatus ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID)
			SELECT DISTINCT CAST(SalesOrderId AS UNIQUEIDENTIFIER)SalesOrderId,SalesOrderCode ,CAST(SalesOrder_BusnOperationSiteId AS UNIQUEIDENTIFIER) SalesOrder_BusnOperationSiteId ,CAST(SalesOrder_CustomerId AS UNIQUEIDENTIFIER)SalesOrder_CustomerId ,CAST(SalesOrderDelivery_CustomerId AS UNIQUEIDENTIFIER)SalesOrderDelivery_CustomerId ,CAST(SalesOrderBilling_CustomerId AS UNIQUEIDENTIFIER)SalesOrderBilling_CustomerId ,CAST(SalesOrderPaying_CustomerId AS UNIQUEIDENTIFIER)SalesOrderPaying_CustomerId ,CAST(SalesOrder_SalesTypeId AS UNIQUEIDENTIFIER)SalesOrder_SalesTypeId ,CAST(SalesOrder_MovementTypeId AS UNIQUEIDENTIFIER) SalesOrder_MovementTypeId ,CAST(SalesOrder_ContactId AS UNIQUEIDENTIFIER)SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate ,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,CAST(SalesOrder_CancellationReasonId AS UNIQUEIDENTIFIER) SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,SalesOrder_PriceListId ,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,SalesOrderStatus ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a WITH (NOLOCK)
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b WITH (NOLOCK) on a.ayo_so_code = b.ayo_so_code
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code
			WHERE ISNULL(b.ayo_so_code,'''') = '''' AND ISNULL(c.SalesOrderCode,'''') <> '''' AND a.sales_order_status = ''C''
			AND RIGHT(a.customer_area,3)= ''' + @areacode + '''
			'
		EXEC(@query_tmp_so);
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        DECLARE @so_err NVARCHAR(4000) = 'Error in logic insert into salesorder: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY--UPDATE CODE COUNTER
		PRINT 'UPDATE CODE COUNTER'
		SET @MaxSalesOrderCode = (SELECT MAX(SalesOrderCode) FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a 
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE ISNULL(c.SalesOrderCode,'') <> '' AND RIGHT(a.customer_area,3)= ''+@areacode+'')

		--select * from CodeNumberCounter where CodeNumberCounterCode='salesorder' --2291505

		PRINT CONCAT('SOCODE:',@MaxSalesOrderCode)		
		PRINT CONCAT('AREACODE:',@areacode)		
		 
		IF(ISNULL(@MaxSalesOrderCode,'')) <> ''
		BEGIN
		    DECLARE @Current_MaxSalesOrderCode INT = CONVERT(INT, RIGHT(@MaxSalesOrderCode,3));
			DECLARE @Master_MaxSalesOrderCode INT;
			SET @Master_MaxSalesOrderCode = (SELECT CodeNumberCounterCounter FROM dbo.CodeNumberCounter WHERE CodeNumberCounterCode='salesorder');
			PRINT CONCAT('CURRENT:',@Current_MaxSalesOrderCode);
			PRINT CONCAT('MASATER:',@Master_MaxSalesOrderCode);
			IF(@Current_MaxSalesOrderCode > @Master_MaxSalesOrderCode)
			BEGIN
				UPDATE dbo.CodeNumberCounter SET CodeNumberCounterCounter= RIGHT(@MaxSalesOrderCode,7),CodeNumberCounterModDate=getdate() WHERE CodeNumberCounterCode='salesorder';
				PRINT 'UPDATE CODE COUNTER SUCCESS'
			END
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        DECLARE @xx_err NVARCHAR(4000) = 'Error in logic update CodeNumberCounter: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --UPDATE SALES ORDER ISMS
		PRINT 'UPDATE SALES ORDER ISMS'
		UPDATE dbo.SalesOrder 
		SET SalesOrderStatus = c.SalesOrderStatus,
			SalesOrder_CancellationReasonId = c.SalesOrder_CancellationReasonId,
			SalesOrderModDate = c.SalesOrderModDate
		FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b on a.ayo_so_code = b.ayo_so_code
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE SalesOrder.SalesOrderCode = a.sales_order_code AND ISNULL(b.ayo_so_code,'') <> '' AND ISNULL(c.SalesOrderCode,'') <> '' AND RIGHT(b.customer_area,3) = ''+@areacode+'';
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic update into SalesOrder: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --INSERT TO SALESORDER HISTORY LINK AYO
		PRINT 'INSERT TO SALESORDER HISTORY LINK AYO'
		INSERT INTO ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderResult]([sales_order_code], [salesman_code], [salesman_name], [plant_code], [sales_type], [customer_code], [customer_sales_point], [customer_area], [sales_order_date], [delivery_date], [price_list_code], [sales_order_net_amount], [sales_order_status], [cancellation_reason], [confirmation_no_block_customer], [sales_order_ipad_order_id], [sales_order_booking_id], [approval_status], [ayo_so_code], [updated_at], [csv_filename], [file_sequence],dbname,exec_success)
		SELECT c.SalesOrderCode, a.[salesman_code], a.[salesman_name], a.[plant_code], a.[sales_type], a.[customer_code], a.[customer_sales_point], a.[customer_area], a.[sales_order_date], a.[delivery_date], a.[price_list_code], a.[sales_order_net_amount], a.[sales_order_status], a.[cancellation_reason], a.[confirmation_no_block_customer], a.[sales_order_ipad_order_id], a.[sales_order_booking_id], a.[approval_status], a.[ayo_so_code], a.[updated_at], a.[csv_filename], a.[file_sequence],@dbname,1 
		FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a WITH (NOLOCK)
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b WITH (NOLOCK) on a.ayo_so_code = b.ayo_so_code
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE ISNULL(b.ayo_so_code,'') = '' AND ISNULL(c.SalesOrderCode,'') <> '';
		
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err  = 'Error in logic INSERT into [iSMSBV1_SalesOrderResult]: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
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
			LEFT JOIN dbo.SalesOrder ON SalesOrder.SalesOrderId = isms.SalesOrderId
			INNER JOIN dbo.Customer ON Customer.CustomerId = SalesOrder.SalesOrder_CustomerId
			INNER JOIN dbo.CustomerType ON CustomerType.CustomerTypeId = Customer.Customer_CustomerTypeId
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
 
    BEGIN TRY --INSERT SALES ORDER ITEM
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
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountDocCur,
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountBasCur,
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountSbsCur,
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountOrgCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountDocCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountBasCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountSbsCur,
				(sopr.quantity*sopr.net_amount) AS SalesOrderProductNetAmountOrgCur,
				0 AS SalesOrderProductIsFreeIte,
				NULL AS SalesOrderProduct_DiscountId,
				'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderProductModUserId,
				getdate() AS SalesOrderProductModDate,
				SalesOrderDDMSiteId AS SalesOrderProductDDMSiteId,
				SalesOrderDDMBatch AS SalesOrderProductDDMSiteId
				FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sor
				INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderProductRaw] sopr on sopr.ayo_so_code = sor.ayo_so_code
				INNER JOIN SalesOrder so On So.SalesOrderCode = sor.sales_order_code
				INNER JOIN Product p on p.productcode = sopr.product_code
				INNER JOIN ProductConversionRule pr ON p.ProductId = pr.ProductConversionRule_ProductId
				INNER JOIN UnitOfMeasure uom ON pr.ProductConversionRule_UnitOfMeasureId = uom.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
				INNER JOIN PriceListProduct pp ON pr.ProductConversionRuleId = pp.PriceListProduct_ProductConversionRuleId AND pp.PriceListProduct_PriceListId = so.SalesOrder_PriceListId
				--INNER JOIN TaxProduct tp on tp.TaxProduct_ProductId = p.ProductId
				--INNER JOIN Tax t on t.TaxId = tp.TaxProduct_TaxId
				WHERE LEFT(sopr.sales_order_code,3) = @areacode
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into [SalesOrderItem]: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO Movement
		--PRINT INSERT INTO Movement
		DECLARE @MovementProductListId UNIQUEIDENTIFIER = newid()

		INSERT INTO MovementProductList (MovementProductListId,MovementProductListModUserId,MovementProductListModDate,MovementProductListDDMSiteId,MovementProductListDDMBatch)
		SELECT @MovementProductListId AS MovementProductListId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductListModUserId,getdate() AS MovementProductListModDate,@currDDMSite AS MovementProductListDDMSiteId,@currDDMBatch AS MovementProductListDDMBatch 

		--INSERT INTO MovementProduct (
		--	MovementProductId,
		--	MovementProduct_ProductConversionRuleId,
		--	MovementProduct_MovementProductListId,
		--	MovementProductQuantity,
		--	MovementProductModUserId,
		--	MovementProductModDate,
		--	MovementProductDDMSiteId,
		--	MovementProductDDMBatch
		--	)
		--SELECT DISTINCT newid() AS MovementProductId
		--	,ProductConversionRuleId AS MovementProduct_ProductConversionRuleId
		--	,@MovementProductListId AS MovementProduct_MovementProductListId
		--	,amount AS MovementProductQuantity
		--	,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductModUserId
		--	,getdate() AS MovementProductModDate
		--	,@currDDMSite AS MovementProductDDMSiteId
		--	,@currDDMBatch AS MovementProductDDMBatch
		--FROM [#tempSO]
		--INNER JOIN Product ON Product.ProductSRCCode = [#tempSO].product_code
		--INNER JOIN ProductConversionRule ON Product.ProductId = ProductConversionRule.ProductConversionRule_ProductId
		--INNER JOIN SalesOrder ON SalesOrder.SalesOrderId = [#tempSO].batchid
		--INNER JOIN UnitOfMeasure ON ProductConversionRule.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId
		--	AND UnitOfMeasureCode = 'PACK' --MovementEndPointFrom 
	END TRY 
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into [SalesOrderItem]: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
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
		ROLLBACK TRANSACTION;
	END;
 
END CATCH;
select * from @ErrorLog