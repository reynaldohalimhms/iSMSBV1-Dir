USE SMSINDONESIA_SUB_DEV;
DECLARE @env varchar(3) = 'DEV';
DECLARE @areacode varchar(3) = 'SUB';
DECLARE @dbname varchar(50) = 'SMSINDONESIA_SUB_DEV';
DECLARE @filename varchar(40) = 'transaction_1_20240802111443.zip';

DECLARE @MaxSalesOrderCode varchar(20)
DECLARE @MaxSalesOrderInvoiceCode varchar(20)
DECLARE @MaxReceiptCode varchar(20)
DECLARE @MaxReceiptInvoiceCode varchar(20)
DECLARE @MaxMovementCode varchar(20)

DECLARE @query_tmp_so VARCHAR(MAX);
DECLARE @query_tmp_so_update VARCHAR(MAX);
DECLARE @query_tmp_counter VARCHAR(MAX);
DECLARE @query_tmp_log VARCHAR(MAX);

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
 
BEGIN TRY --INSERT INTO OTHER ACTION
BEGIN TRANSACTION;
    BEGIN TRY -- NO 1: CALL SP INSERT ISMS SO TEMP
		PRINT 'CALL SP INSERT ISMS SO TEMP'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_SalesOrderTemp] @Environment=@env
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        DECLARE @so_err NVARCHAR(4000) = 'Error in CALL SP INSERT ISMS SO TEMP: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY -- NO 2: INSERT INTO SALES ORDER
		PRINT 'INSERT INTO SALES ORDER'
		SET @query_tmp_so = '
			INSERT INTO dbo.SalesOrder(SalesOrderId,SalesOrderCode ,SalesOrder_BusnOperationSiteId ,SalesOrder_CustomerId ,SalesOrderDelivery_CustomerId ,SalesOrderBilling_CustomerId ,SalesOrderPaying_CustomerId ,SalesOrder_SalesTypeId ,SalesOrder_MovementTypeId ,SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate ,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,SalesOrder_PriceListId ,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,SalesOrderStatus ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID)
			SELECT DISTINCT CAST(c.SalesOrderId AS UNIQUEIDENTIFIER)SalesOrderId,SalesOrderCode ,CAST(SalesOrder_BusnOperationSiteId AS UNIQUEIDENTIFIER) SalesOrder_BusnOperationSiteId ,CAST(SalesOrder_CustomerId AS UNIQUEIDENTIFIER)SalesOrder_CustomerId ,CAST(SalesOrderDelivery_CustomerId AS UNIQUEIDENTIFIER)SalesOrderDelivery_CustomerId ,CAST(SalesOrderBilling_CustomerId AS UNIQUEIDENTIFIER)SalesOrderBilling_CustomerId ,CAST(SalesOrderPaying_CustomerId AS UNIQUEIDENTIFIER)SalesOrderPaying_CustomerId ,CAST(SalesOrder_SalesTypeId AS UNIQUEIDENTIFIER)SalesOrder_SalesTypeId ,CAST(SalesOrder_MovementTypeId AS UNIQUEIDENTIFIER) SalesOrder_MovementTypeId ,CAST(SalesOrder_ContactId AS UNIQUEIDENTIFIER)SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate ,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,CAST(SalesOrder_CancellationReasonId AS UNIQUEIDENTIFIER) SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,SalesOrder_PriceListId ,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,SalesOrderStatus ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a WITH (NOLOCK)
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b WITH (NOLOCK) on a.ayo_so_code = b.ayo_so_code
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code
			WHERE ISNULL(b.ayo_so_code,'''') = '''' AND ISNULL(c.SalesOrderCode,'''') <> ''''
			AND RIGHT(a.customer_area,3)= ''' + @areacode + ''' AND a.sales_order_status = ''C''
			'
		EXEC(@query_tmp_so);
		PRINT 'INSERT INTO SALES ORDER DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err  = 'Error in logic insert into salesorder: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY--UPDATE CODE COUNTER SO
		PRINT 'UPDATE CODE COUNTER'
		SET @MaxSalesOrderCode = (SELECT MAX(SalesOrderCode) FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a 
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE RIGHT(a.customer_area,3)= ''+@areacode+'')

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

	BEGIN --UPDATE STATUS SALES ORDER ISMS
		PRINT 'UPDATE SALES ORDER ISMS'
		UPDATE s 
		SET s.SalesOrderStatus = c.SalesOrderStatus,
			s.SalesOrder_CancellationReasonId = c.SalesOrder_CancellationReasonId,
			s.SalesOrderModDate = c.SalesOrderModDate
		FROM  dbo.SalesOrder s
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b on b.sales_order_code = s.salesordercode
		INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a ON a.ayo_so_code = b.ayo_so_code
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE 
		ISNULL(b.ayo_so_code,'') <> '' AND ISNULL(c.SalesOrderCode,'') <> '' AND a.sales_order_status='X'	AND RIGHT(b.customer_area,3) = ''+@areacode+'';
		PRINT 'UPDATE SALES ORDER ISMS DONE'
	END

	BEGIN --INSERT TO SALESORDER HISTORY LINK AYO
		PRINT 'INSERT TO SALESORDER HISTORY LINK AYO'
		INSERT INTO ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderResult](sales_order_id,[sales_order_code], [salesman_code], [salesman_name], [plant_code], [sales_type], [customer_code], [customer_sales_point], [customer_area], [sales_order_date], [delivery_date], [price_list_code], [sales_order_net_amount], [sales_order_status], [cancellation_reason], [confirmation_no_block_customer], [sales_order_ipad_order_id], [sales_order_booking_id], [approval_status], [ayo_so_code], [updated_at], [csv_filename], [file_sequence],dbname,exec_success)
		SELECT c.SalesOrderId, c.SalesOrderCode, a.[salesman_code], a.[salesman_name], a.[plant_code], a.[sales_type], a.[customer_code], a.[customer_sales_point], a.[customer_area], a.[sales_order_date], a.[delivery_date], a.[price_list_code], a.[sales_order_net_amount], a.[sales_order_status], a.[cancellation_reason], a.[confirmation_no_block_customer], a.[sales_order_ipad_order_id], a.[sales_order_booking_id], a.[approval_status], a.[ayo_so_code], a.[updated_at], a.[csv_filename], a.[file_sequence],@dbname,1 
		FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a WITH (NOLOCK)
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b WITH (NOLOCK) on a.ayo_so_code = b.ayo_so_code
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code
		WHERE ISNULL(b.ayo_so_code,'') = '' AND ISNULL(c.SalesOrderCode,'') <> '';
		PRINT 'INSERT TO SALESORDER HISTORY LINK AYO DONE'
	END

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
        DECLARE @xx_err NVARCHAR(4000) = 'Error in logic insert into SalesOrderStatusLog: ' + ERROR_MESSAGE(); 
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
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountDocCur,
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountBasCur,
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountSbsCur,
				sopr.net_amount * pp.PricelistProductPrice AS SalesOrderProductGrossAmountOrgCur,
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
				INNER JOIN Product p on p.productcode = sopr.product_code
				INNER JOIN ProductConversionRule pr ON p.ProductId = pr.ProductConversionRule_ProductId 
				INNER JOIN UnitOfMeasure UOM ON pr.ProductConversionRule_UnitOfMeasureId = UOM.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
				LEFT JOIN PriceListProduct PP ON pr.ProductConversionRuleId = pp.PriceListProduct_ProductConversionRuleId AND pp.PriceListProduct_PriceListId = SO.SalesOrder_PriceListId
				WHERE RIGHT(sor.customer_area,3) = @areacode AND ISNULL(sox.SalesOrderCode,'') =''
		 PRINT 'INSERT SALES ORDER ITEM DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into [SalesOrderItem]: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY -- INSERT MOVEMENT
		DECLARE @CURRENT_SO INT = (SELECT COUNT(1) FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor 
		INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr on sor.ayo_so_code = sr.ayo_so_code WHERE RIGHT(sr.customer_area,3) = @areacode and sor.approval_status='A')
		if(@CURRENT_SO > 0)
		BEGIN
			BEGIN --INSERT MovementProductList
				PRINT 'INSERT MovementProductList'
				INSERT INTO [ISMSINTDB_ID].[dbo].iSMSBV1_MovementProductListResult (MovementProductListId,MovementProductListModUserId,MovementProductListModDate,MovementProductListDDMSiteId,MovementProductListDDMBatch,AyoSalesOrderCode,SalesOrderCode,AreaCode)
				SELECT 
					newid() AS MovementProductListId,
					'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductListModUserId,
					getdate() AS MovementProductListModDate,
					ddm.SiteInfo_DDMSiteId AS MovementProductListDDMSiteId,
					ddm.SiteInfoDDMBatch AS MovementProductListDDMBatch, 
					sr.ayo_so_code AyoSalesOrderCode,
					sr.sales_order_code SalesOrderCode,
					RIGHT(sr.customer_area,3) AreaCode 
				FROM
					[ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK)
				INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr WITH (NOLOCK) on sor.ayo_so_code = sr.ayo_so_code
				CROSS APPLY (SELECT	TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM	dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
				WHERE
					RIGHT(sor.customer_area,3)= @areacode AND sor.approval_status ='A' 

				INSERT INTO MovementProductList (MovementProductListId,MovementProductListModUserId,MovementProductListModDate,MovementProductListDDMSiteId,MovementProductListDDMBatch)
				SELECT MovementProductListId,MovementProductListModUserId,MovementProductListModDate,MovementProductListDDMSiteId,MovementProductListDDMBatch
				FROM [ISMSINTDB_ID].[dbo].iSMSBV1_MovementProductListResult mvp
				INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK) ON sor.ayo_so_code = mvp.AyoSalesOrderCode
				WHERE mvp.areacode = @areacode AND sor.approval_status ='A' 
				PRINT 'INSERT MovementProductList DONE'
			END
			
			BEGIN --INSERT TO MovementProduct
				PRINT 'INSERT TO MovementProduct'
				INSERT INTO MovementProduct (MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch)
				SELECT 
				DISTINCT
					newid() MovementProductId,
					pr.ProductConversionRuleId MovementProduct_ProductConversionRuleId,
					mp.MovementProductListId MovementProduct_MovementProductListId,
					issopr.quantity MovementProductQuantity,
					'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementProductModUserId,
					GETDATE()  MovementProductModDate,
					ddm.SiteInfo_DDMSiteId MovementProductDDMSiteId,
					ddm.SiteInfoDDMBatch MovementProductDDMBatch
				FROM
					[ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK)
				INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderProductRaw issopr WITH (NOLOCK) on issopr.ayo_so_code = sor.ayo_so_code 
				INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr WITH (NOLOCK) on sor.ayo_so_code = sr.ayo_so_code
				INNER JOIN SalesOrder so WITH (NOLOCK) on so.SalesOrderCode = sr.sales_order_code
				INNER JOIN SalesOrderProduct sop WITH (NOLOCK) on sop.SalesOrderProduct_SalesOrderId = so.SalesOrderId
				INNER JOIN ProductConversionRule pr WITH (NOLOCK) ON pr.ProductConversionRuleId = sop.SalesOrderProduct_ProductConversionRuleId 
				INNER JOIN Product p WITH (NOLOCK) on p.productcode = issopr.product_code AND p.ProductId = pr.ProductConversionRule_ProductId 
				INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_MovementProductListResult mp on mp.SalesOrderCode = so.SalesOrderCode
				INNER JOIN UnitOfMeasure WITH (NOLOCK) ON pr.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
				CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
				WHERE RIGHT(sor.customer_area,3) = @areacode AND sor.approval_status ='A' 
				PRINT 'INSERT TO MovementProduct DONE'
			END
			
			BEGIN --INSERT TO MovementEndPoint
				PRINT 'INSERT TO MovementEndPoint - status B'
					INSERT INTO MovementEndPoint (MovementEndPointId,MovementEndPointStockStatus,MovementEndPointType,MovementEndPoint_BusnOperationSiteId,MovementEndPoint_CustomerId,MovementEndPoint_EmployeeId,MovementEndPoint_LocationId,MovementEndPoint_JobFunctionId,
								MovementEndPoint_PositionId,MovementEndPoint_MovementProductListId,MovementEndPointModUserId,MovementEndPointModDate,MovementEndPointDDMSiteId,MovementEndPointDDMBatch)
					SELECT 
					newid() MovementEndPointId,
					'O' MovementEndPointStockStatus,
					'B' MovementEndPointType,
					SalesOrder_BusnOperationSiteId MovementEndPoint_BusnOperationSiteId,
					NULL MovementEndPoint_CustomerId,
					NULL MovementEndPoint_EmployeeId,
					Location.LocationId MovementEndPoint_LocationId,
					NULL MovementEndPoint_JobFunctionId,
					NULL MovementEndPoint_PositionId,
					mp.MovementProductListId MovementEndPoint_MovementProductListId,
					'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementEndPointModUserId,
					GETDATE() MovementEndPointModDate,
					SiteInfo_DDMSiteId MovementEndPointDDMSiteId,
					SiteInfoDDMBatch MovementEndPointDDMBatch
					FROM
						[ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK)
					INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderProductRaw issopr WITH (NOLOCK) on issopr.ayo_so_code = sor.ayo_so_code
					INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr WITH (NOLOCK) on sor.ayo_so_code = sr.ayo_so_code
					INNER JOIN SalesOrder so WITH (NOLOCK) on so.SalesOrderCode = sr.sales_order_code
					INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_MovementProductListResult mp on mp.SalesOrderCode = so.SalesOrderCode
					INNER JOIN dbo.Location WITH (NOLOCK) ON dbo.Location.Location_BusnOperationSiteId = so.SalesOrder_BusnOperationSiteId
					INNER JOIN dbo.LocationType WITH (NOLOCK) ON dbo.Location.Location_LocationTypeId = dbo.LocationType.LocationTypeId AND locationtypecode = 'MAIN'
					CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
					WHERE RIGHT(sor.customer_area,3)=@areacode AND sor.approval_status ='A' 
				PRINT 'INSERT TO MovementEndPoint - status B DONE'

				PRINT 'INSERT TO MovementEndPoint - status C'
					INSERT INTO MovementEndPoint (MovementEndPointId,MovementEndPointStockStatus,MovementEndPointType,MovementEndPoint_BusnOperationSiteId,MovementEndPoint_CustomerId,MovementEndPoint_EmployeeId,MovementEndPoint_LocationId,MovementEndPoint_JobFunctionId,
								MovementEndPoint_PositionId,MovementEndPoint_MovementProductListId,MovementEndPointModUserId,MovementEndPointModDate,MovementEndPointDDMSiteId,MovementEndPointDDMBatch)
					SELECT 
					newid() MovementEndPointId,
					'O' MovementEndPointStockStatus,
					'C' MovementEndPointType,
					NULL MovementEndPoint_BusnOperationSiteId,
					so.SalesOrder_CustomerId MovementEndPoint_CustomerId,
					NULL MovementEndPoint_EmployeeId,
					Location.LocationId MovementEndPoint_LocationId,
					NULL MovementEndPoint_JobFunctionId,
					NULL MovementEndPoint_PositionId,
					mp.MovementProductListId MovementEndPoint_MovementProductListId,
					'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementEndPointModUserId,
					GETDATE() MovementEndPointModDate,
					SiteInfo_DDMSiteId MovementEndPointDDMSiteId,
					SiteInfoDDMBatch MovementEndPointDDMBatch
					FROM
						[ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK)
					INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderProductRaw issopr WITH (NOLOCK) on issopr.ayo_so_code = sor.ayo_so_code
					INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr WITH (NOLOCK) on sor.ayo_so_code = sr.ayo_so_code
					INNER JOIN SalesOrder so WITH (NOLOCK) on so.SalesOrderCode = sr.sales_order_code
					INNER JOIN [ISMSINTDB_ID].[dbo].MovementProductListResult mp on mp.SalesOrderCode = so.SalesOrderCode
					CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
					WHERE RIGHT(sor.customer_area,3)=@areacode AND sor.approval_status ='A' 
				PRINT 'INSERT TO MovementEndPoint - status C DONE'
			END

			BEGIN --INSERT INTO MovementEndpoint-INTDB
					PRINT 'INSERT INTO MovementEndpoint-INTDB'
					INSERT INTO [ISMSINTDB_ID].[dbo].iSMSBV1_MovementEndPointResult (MovementEndPointId,MovementEndPointStockStatus,MovementEndPointType,MovementEndPoint_BusnOperationSiteId,MovementEndPoint_CustomerId,MovementEndPoint_EmployeeId,MovementEndPoint_LocationId,MovementEndPoint_JobFunctionId,
								MovementEndPoint_PositionId,MovementEndPoint_MovementProductListId,MovementEndPointModUserId,MovementEndPointModDate,MovementEndPointDDMSiteId,MovementEndPointDDMBatch,SalesOrderCode,AreaCode,MovementEndPointTarget)
					SELECT 
					newid() MovementEndPointId,
					'O' MovementEndPointStockStatus,
					'B' MovementEndPointType,
					SalesOrder_BusnOperationSiteId MovementEndPoint_BusnOperationSiteId,
					NULL MovementEndPoint_CustomerId,
					NULL MovementEndPoint_EmployeeId,
					Location.LocationId MovementEndPoint_LocationId,
					NULL MovementEndPoint_JobFunctionId,
					NULL MovementEndPoint_PositionId,
					mp.MovementProductListId MovementEndPoint_MovementProductListId,
					'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementEndPointModUserId,
					GETDATE() MovementEndPointModDate,
					SiteInfo_DDMSiteId MovementEndPointDDMSiteId,
					SiteInfoDDMBatch MovementEndPointDDMBatch,
					sr.sales_order_code,
					@areacode,'FROM'
					FROM
						[ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK)
					INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderProductRaw issopr WITH (NOLOCK) on issopr.ayo_so_code = sor.ayo_so_code
					INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr WITH (NOLOCK) on sor.ayo_so_code = sr.ayo_so_code
					INNER JOIN SalesOrder so WITH (NOLOCK) on so.SalesOrderCode = sr.sales_order_code
					INNER JOIN [ISMSINTDB_ID].[dbo].MovementProductListResult mp on mp.SalesOrderCode = so.SalesOrderCode
					INNER JOIN dbo.Location WITH (NOLOCK) ON dbo.Location.Location_BusnOperationSiteId = so.SalesOrder_BusnOperationSiteId
					INNER JOIN dbo.LocationType WITH (NOLOCK) ON dbo.Location.Location_LocationTypeId = dbo.LocationType.LocationTypeId AND locationtypecode = 'MAIN'
					CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
					WHERE RIGHT(sor.customer_area,3)=@areacode AND sor.approval_status ='A' 

					PRINT 'INSERT INTO MovementEndpoint-INTDB'
					INSERT INTO [ISMSINTDB_ID].[dbo].iSMSBV1_MovementEndPointResult (MovementEndPointId,MovementEndPointStockStatus,MovementEndPointType,MovementEndPoint_BusnOperationSiteId,MovementEndPoint_CustomerId,MovementEndPoint_EmployeeId,MovementEndPoint_LocationId,MovementEndPoint_JobFunctionId,
								MovementEndPoint_PositionId,MovementEndPoint_MovementProductListId,MovementEndPointModUserId,MovementEndPointModDate,MovementEndPointDDMSiteId,MovementEndPointDDMBatch,SalesOrderCode,AreaCode,MovementEndPointTarget)
					SELECT 
					newid() MovementEndPointId,
					'O' MovementEndPointStockStatus,
					'C' MovementEndPointType,
					NULL MovementEndPoint_BusnOperationSiteId,
					so.SalesOrder_CustomerId MovementEndPoint_CustomerId,
					NULL MovementEndPoint_EmployeeId,
					Location.LocationId MovementEndPoint_LocationId,
					NULL MovementEndPoint_JobFunctionId,
					NULL MovementEndPoint_PositionId,
					mp.MovementProductListId MovementEndPoint_MovementProductListId,
					'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementEndPointModUserId,
					GETDATE() MovementEndPointModDate,
					SiteInfo_DDMSiteId MovementEndPointDDMSiteId,
					SiteInfoDDMBatch MovementEndPointDDMBatch,
					sr.sales_order_code,
					@areacode,'TO'

					FROM
						[ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK)
					INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderProductRaw issopr WITH (NOLOCK) on issopr.ayo_so_code = sor.ayo_so_code
					INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr WITH (NOLOCK) on sor.ayo_so_code = sr.ayo_so_code
					INNER JOIN SalesOrder so WITH (NOLOCK) on so.SalesOrderCode = sr.sales_order_code
					INNER JOIN [ISMSINTDB_ID].[dbo].MovementProductListResult mp on mp.SalesOrderCode = so.SalesOrderCode
					CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
					WHERE RIGHT(sor.customer_area,3)=@areacode AND sor.approval_status ='A' 
			END
		END
		
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into So Movement: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --INSERT MOVEMENT TO TABLE MOVEMENT TEMP
		PRINT 'INSERT MOVEMENT TO TABLE MOVEMENT TEMP'
			INSERT INTO [ISMSINTDB_ID].[dbo].iSMSBV1_Movement_iSMS (MovementId,MovementCode,MovementDescription,MovementDate,MovementReason,MovementStatus,Movement_CancellationReasonId
					,MovementLegalNumber,Movement_MovementTypeId,MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId
					,Movement_TransportCompanyId,MovementTransportCompanyVehiclePlateNumber,MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber
					,MovementTransportCompanyContractNumber,MovementFrom_JourneyId,MovementTo_JourneyId,Movement_SalesOrderId,Movement_PurchaseOrderId,Movement_ReconciliationId
					,MovementParent_MovementId,MovementPosted,MovementPrinted,MovementModUserId,MovementModDate,MovementDDMSiteId
					,MovementDDMBatch,MovementIsPostedToItrack,MovementIsPostedAfterCancellation,SalesOrderCode,AreaCode)
			select newid() MovementId, tbl.*
			FROM (
					SELECT 
						DISTINCT 
						CONCAT(RTRIM(RIGHT(sor.customer_area,3)),FORMAT((rx.CodeNumberCounterCounter + 1) + (ROW_NUMBER() OVER(ORDER BY sor.updated_at) -1),'0000000')) AS MovementCode,
						'' AS MovementDescription ,
						sor.delivery_date AS MovementDate ,
						NULL AS MovementReason ,
						'E' AS MovementStatus ,
						NULL AS Movement_CancellationReasonId ,
						NULL AS MovementLegalNumber ,
						'5480E8CE-F7FB-475A-95E7-CFA0CA387F22' AS Movement_MovementTypeId ,
						mvFrom.MovementEndPointId MovementFrom_MovementEndPointId ,
						mvTo.MovementEndPointId MovementTo_MovementEndPointId ,
						NULL AS MovementRedirect_MovementEndPointId ,
						NULL AS Movement_TransportCompanyId ,
						NULL AS MovementTransportCompanyVehiclePlateNumber ,
						NULL AS MovementTransportCompanyDriverName ,
						NULL AS MovementTransportCompanyLicenceNumber ,
						NULL AS MovementTransportCompanyContractNumber ,
						NULL AS MovementFrom_JourneyId ,
						NULL AS MovementTo_JourneyId ,
						sr.sales_order_id AS Movement_SalesOrderId ,
						NULL AS Movement_PurchaseOrderId ,
						NULL AS Movement_ReconciliationId ,
						NULL AS MovementParent_MovementId ,
						'0' AS MovementPosted ,
						'0' AS MovementPrinted ,
						'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementModUserId ,
						getdate() AS MovementModDate ,
						SiteInfo_DDMSiteId AS MovementDDMSiteId ,
						SiteInfoDDMBatch AS MovementDDMBatch ,
						'0' AS MovementIsPostedToItrack ,
						'0' AS MovementIsPostedAfterCancellation,
						sr.sales_order_code SalesOrderCode,
						@areacode AreaCode
					FROM
						[ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderRaw] sor WITH (NOLOCK)
					INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sr WITH (NOLOCK) on sor.ayo_so_code = sr.ayo_so_code
					OUTER APPLY (
						SELECT TOP 1 en.MovementEndPointId from [ISMSINTDB_ID].[dbo].iSMSBV1_MovementEndPointResult en 
						WHERE en.SalesOrderCode = sr.sales_order_code and en.MovementEndPointTarget = 'FROM'
					) mvFrom
					OUTER APPLY (
						SELECT TOP 1 en.MovementEndPointId from [ISMSINTDB_ID].[dbo].iSMSBV1_MovementEndPointResult en 
						WHERE en.SalesOrderCode = sr.sales_order_code and en.MovementEndPointTarget = 'TO'
					) mvTo
					CROSS APPLY (
						SELECT
						CodeNumberCounterCounter,
						CodeNumberCounterDigitCount
						FROM dbo.CodeNumberCounter c
						WITH (ROWLOCK) where c.CodeNumberCounterCode='MOVEMENT'
					) rx 
					CROSS APPLY ( SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM	dbo.SiteInfo WITH (NOLOCK)	WHERE	RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
					WHERE
						RIGHT(sor.customer_area,3)= @areacode AND sor.approval_status ='A' 
			) as tbl
		PRINT 'INSERT MOVEMENT TO TABLE MOVEMENT DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into So Movement: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY--INSERT MOVEMENT 
		INSERT INTO MOVEMENT(MovementId,MovementCode,MovementDescription,MovementDate,MovementReason,MovementStatus,Movement_CancellationReasonId
					,MovementLegalNumber,Movement_MovementTypeId,MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId
					,Movement_TransportCompanyId,MovementTransportCompanyVehiclePlateNumber,MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber
					,MovementTransportCompanyContractNumber,MovementFrom_JourneyId,MovementTo_JourneyId,Movement_SalesOrderId,Movement_PurchaseOrderId,Movement_ReconciliationId
					,MovementParent_MovementId,MovementPosted,MovementPrinted,MovementModUserId,MovementModDate,MovementDDMSiteId
					,MovementDDMBatch,MovementIsPostedToItrack,MovementIsPostedAfterCancellation)
		SELECT MovementId,MovementCode,MovementDescription,MovementDate,MovementReason,MovementStatus,Movement_CancellationReasonId
					,MovementLegalNumber,Movement_MovementTypeId,MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId
					,Movement_TransportCompanyId,MovementTransportCompanyVehiclePlateNumber,MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber
					,MovementTransportCompanyContractNumber,MovementFrom_JourneyId,MovementTo_JourneyId,Movement_SalesOrderId,Movement_PurchaseOrderId,Movement_ReconciliationId
					,MovementParent_MovementId,MovementPosted,MovementPrinted,MovementModUserId,MovementModDate,MovementDDMSiteId
					,MovementDDMBatch,MovementIsPostedToItrack,MovementIsPostedAfterCancellation
		FROM [ISMSINTDB_ID].[dbo].iSMSBV1_Movement_iSMS Where AreaCode= @areacode
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into So Movement: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --INSERT MOVEMENT TO TABLE MOVEMENT HISTORY
		PRINT 'INSERT MOVEMENT TO TABLE MOVEMENT'
		    INSERT INTO [ISMSINTDB_ID].[dbo].[iSMSBV1_MovementResult] (MovementId,MovementCode,MovementDescription,MovementDate,MovementReason,MovementStatus,Movement_CancellationReasonId
					,MovementLegalNumber,Movement_MovementTypeId,MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId
					,Movement_TransportCompanyId,MovementTransportCompanyVehiclePlateNumber,MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber
					,MovementTransportCompanyContractNumber,MovementFrom_JourneyId,MovementTo_JourneyId,Movement_SalesOrderId,Movement_PurchaseOrderId,Movement_ReconciliationId
					,MovementParent_MovementId,MovementPosted,MovementPrinted,MovementModUserId,MovementModDate,MovementDDMSiteId
					,MovementDDMBatch,MovementIsPostedToItrack,MovementIsPostedAfterCancellation,SalesOrderCode,AreaCode)
			 SELECT MovementId,MovementCode,MovementDescription,MovementDate,MovementReason,MovementStatus,Movement_CancellationReasonId
					,MovementLegalNumber,Movement_MovementTypeId,MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId
					,Movement_TransportCompanyId,MovementTransportCompanyVehiclePlateNumber,MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber
					,MovementTransportCompanyContractNumber,MovementFrom_JourneyId,MovementTo_JourneyId,Movement_SalesOrderId,Movement_PurchaseOrderId,Movement_ReconciliationId
					,MovementParent_MovementId,MovementPosted,MovementPrinted,MovementModUserId,MovementModDate,MovementDDMSiteId
					,MovementDDMBatch,MovementIsPostedToItrack,MovementIsPostedAfterCancellation,SalesOrderCode,AreaCode
		FROM [ISMSINTDB_ID].[dbo].iSMSBV1_Movement_iSMS
		PRINT 'INSERT MOVEMENT TO TABLE MOVEMENT DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT into So Movement: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --INSERT COUNTER MOVEMENT
		PRINT 'INSERT COUNTER MOVEMENT'
		PRINT 'UPDATE CODE COUNTER'
		SET @MaxMovementCode = (SELECT max(MovementCode) from [ISMSINTDB_ID].[dbo].iSMSBV1_Movement_iSMS tmp WHERE tmp.areacode=@areacode)

		--select * from CodeNumberCounter where CodeNumberCounterCode='salesorder' --2291505
		IF(ISNULL(@MaxMovementCode,'')) <> ''
		BEGIN
			DECLARE @Current_MaxMovementCode INT = CONVERT(INT, RIGHT(@MaxMovementCode,7));
			DECLARE @Master_MaxMovementCode INT;
			SET @Master_MaxMovementCode = (SELECT CodeNumberCounterCounter FROM dbo.CodeNumberCounter WHERE CodeNumberCounterCode='MOVEMENT');
			IF(@Current_MaxMovementCode > @Master_MaxMovementCode)
			BEGIN
				UPDATE dbo.CodeNumberCounter SET CodeNumberCounterCounter= RIGHT(@MaxSalesOrderInvoiceCode,7),CodeNumberCounterModDate=getdate(),CodeNumberCounterModUserId='EA8DA450-4564-4359-9D08-DCDB3591AD16' 
				WHERE CodeNumberCounterCode='MOVEMENT';
				PRINT 'UPDATE CODE COUNTER SUCCESS'
			END
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic Update Counter: ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --INSERT MOVEMENT LOCATION
					INSERT INTO LocationProductQuantity (LocationProductQuantityId,LocationProductQuantity_LocationId,LocationProductQuantityOK_ProductConversionRuleId	,LocationProductQuantityOKStock
						,LocationProductQuantityDamaged_ProductConversionRuleId	,LocationProductQuantityDamagedStock,LocationProductQuantityExpired_ProductConversionRuleId
						,LocationProductQuantityExpiredStock,LocationProductQuantityModUserId,LocationProductQuantityModDate,LocationProductQuantityDDMSiteId,LocationProductQuantityDDMBatch)
					SELECT NEWID() AS LocationProductQuantityId
						,Location.LocationId AS LocationProductQuantity_LocationId
						,MovementProduct.MovementProduct_ProductConversionRuleId AS LocationProductQuantityOK_ProductConversionRuleId
						,'0' AS LocationProductQuantityOKStock
						,MovementProduct.MovementProduct_ProductConversionRuleId AS LocationProductQuantityDamaged_ProductConversionRuleId
						,0 AS LocationProductQuantityDamagedStock
						,MovementProduct.MovementProduct_ProductConversionRuleId AS LocationProductQuantityExpired_ProductConversionRuleId
						,0 AS LocationProductQuantityExpiredStock
						,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS LocationProductQuantityModUserId
						,GETDATE() AS LocationProductQuantityModDate
						,ddm.SiteInfo_DDMSiteId AS LocationProductQuantityDDMSiteId
						,ddm.SiteInfoDDMBatch AS LocationProductQuantityDDMBatch
					FROM MovementProduct WITH (NOLOCK)
					INNER JOIN ProductConversionRule WITH (NOLOCK) ON MovementProduct.MovementProduct_ProductConversionRuleId = ProductConversionRule.ProductConversionRuleId
					INNER JOIN Location WITH (NOLOCK)
					CROSS APPLY ( SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM	dbo.SiteInfo WITH (NOLOCK)	WHERE	RIGHT(SiteInfoDDMSiteDescription,	3) = @areacode) ddm
					INNER JOIN MovementEndPoint WITH (NOLOCK) ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
					INNER JOIN MovementProductList WITH (NOLOCK) ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId ON MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId LEFT JOIN LocationProductQuantity ON Location.LocationId = LocationProductQuantity.LocationProductQuantity_LocationId
						AND ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityOK_ProductConversionRuleId 
						WHERE (MovementEndPoint.MovementEndPointId IN (
							Select DISTINCT MovementEndPointId from [ISMSINTDB_ID].[dbo].iSMSBV1_MovementEndPointResult m WITH (NOLOCK)
							INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderResult issor WITH (NOLOCK) on m.salesordercode = issor.sales_order_code 
							INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor2 WITH (NOLOCK) on issor2.ayo_so_code  = issor.ayo_so_code 
							WHERE m.areacode='SUB' AND issor2.approval_status ='A' AND m.MovementEndPointTarget='TO'
						)) AND (LocationProductQuantity.LocationProductQuantityId IS NULL);

				UPDATE LocationProductQuantity
					SET LocationProductQuantityOKStock = LocationProductQuantityOKStock - MovementProductQuantity
					FROM ProductConversionRule WITH (NOLOCK)
					INNER JOIN LocationProductQuantity ON ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityOK_ProductConversionRuleId
					INNER JOIN Location ON LocationProductQuantity.LocationProductQuantity_LocationId = Location.LocationId
					INNER JOIN MovementEndPoint ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
					INNER JOIN MovementProduct ON ProductConversionRule.ProductConversionRuleId = MovementProduct.MovementProduct_ProductConversionRuleId
					INNER JOIN MovementProductList ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId
						AND MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId
					WHERE (MovementEndPoint.MovementEndPointId IN(
							Select DISTINCT MovementEndPointId from [ISMSINTDB_ID].[dbo].iSMSBV1_MovementEndPointResult m WITH (NOLOCK)
							INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderResult issor WITH (NOLOCK) on m.salesordercode = issor.sales_order_code 
							INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor2 WITH (NOLOCK) on issor2.ayo_so_code  = issor.ayo_so_code 
							WHERE m.areacode='SUB' AND issor2.approval_status ='A' AND m.MovementEndPointTarget='TO'
					))
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic Update Counter: ' + ERROR_MESSAGE(); 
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
			from [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] t
			INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceProductRaw] sopr on sopr.ayo_invoice_code = t.AyoInvoiceCode
			INNER JOIN Product p on p.productcode = sopr.product_code
			INNER JOIN ProductConversionRule pr ON p.ProductId = pr.ProductConversionRule_ProductId 
			CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
			WHERE rtrim(T.AreaCode) = @areacode AND ISNULL(T.AyoInvoiceCodeTrans,'') = ''
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [InvoiceProduct]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --UPDATE INVOICE
		PRINT 'UPDATE INVOICE'
		UPDATE i
			SET i.InvoiceStatus = r.status
		from Invoice i
		INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] t on i.InvoiceCode = t.AyoInvoiceCode
		INNER JOIN [ISMSINTDB_ID].dbo.[iSMSBV1_SalesOrderInvoiceRaw] r ON r.ayo_invoice_code = t.AyoInvoiceCode
		where rtrim(t.AreaCode) = @areacode AND ISNULL(t.AyoInvoiceCodeTrans,'') <> '' 
		PRINT 'UPDATE INVOICE DONE'
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in Update [Invoice]: ' + ERROR_MESSAGE(); 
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
		FROM [ISMSINTDB_ID].dbo.iSMSBV1_Receipt_iSMS r
		LEFT JOIN  [ISMSINTDB_ID].dbo.[iSMSBV1_PaymentResult] p on p.ayo_receipt_code = r.ayoreceiptcode
		WHERE ISNULL(p.receipt_code,'') = '' 
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [Receipt]: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY--UPDATE CODE payment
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
		FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentRaw] p
		INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_Receipt_iSMS] r on p.ayo_receipt_code = r.ayoreceiptcode
		LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentResult] pr on pr.ayo_receipt_code = r.ayoreceiptcode
		where ISNULL(pr.receipt_code,'') =''

	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSER LOGGER Receipt: ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --CALL SP INSERT ISMS SO RECEIPT INVOICE TEMP
		PRINT 'CALL SP INSERT ISMS SO RECEIPT INVOICE TEMP'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_ReceiptInvoiceTemp] @Environment=@env
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP INSERT ISMS SO RECEIPT INVOICE TEMP: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO RECEIPT INVOICE 
		PRINT 'INSERT INTO RECEIPT INVOICE '
		INSERT INTO ReceiptInvoice([ReceiptInvoiceId], [ReceiptInvoice_ReceiptId], [ReceiptInvoice_InvoiceId], [ReceiptInvoiceInvoiceAmountDocCur], [ReceiptInvoiceAllocationAmountBasCur], [ReceiptInvoiceAllocationAmountSbsCur], [ReceiptInvoicePosted], [ReceiptInvoiceModUserId], [ReceiptInvoiceModDate], [ReceiptInvoiceDDMSiteId], [ReceiptInvoiceDDMBatch])
		SELECT ris.[ReceiptInvoiceId], ris.[ReceiptInvoice_ReceiptId], ris.[ReceiptInvoice_InvoiceId], ris.[ReceiptInvoiceInvoiceAmountDocCur], ris.[ReceiptInvoiceAllocationAmountBasCur], ris.[ReceiptInvoiceAllocationAmountSbsCur], ris.[ReceiptInvoicePosted], ris.[ReceiptInvoiceModUserId], ris.[ReceiptInvoiceModDate], ris.[ReceiptInvoiceDDMSiteId], ris.[ReceiptInvoiceDDMBatch]
		FROM [ISMSINTDB_ID].dbo.iSMSBV1_ReceiptInvoice_iSMS ris 
		LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_InvoicePaymentResult] ir on ir.ayo_invoice_code =ris.AyoInvoiceCode AND ir.receipt_code = ris.AyoReceiptCode
		where ISNULL(ir.invoice_code,'') ='' AND ris.AreaCode = @areacode
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP INSERT ISMS SO RECEIPT INVOICE: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;
	 
	BEGIN TRY --SO CANCELLATION
		DECLARE @TOT_CANCEL_SO INT= (SELECT COUNT(1) FROM [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw Where sales_order_status='X')
		IF(@TOT_CANCEL_SO>0)
		BEGIN
			
			Update sox
				SET sox.sales_order_status = sorx.sales_order_status
			SELECT sorx.sales_order_status FROM [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderResult sox 
			INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw sorx on sorx.ayo_so_code = sox.ayo_so_code
			WHERE sorx.sales_order_status='X' and RIGHT(sorx.customer_area,3) = @areacode

			UPDATE so
				SET so.SalesOrderStatus = sorr.sales_order_status
			SELECT sorr.sales_order_status From SalesOrder so 
			INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderResult sor on so.salesordercode = sor.sales_order_code
			INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw sorr on sorr.ayo_so_code = sor.ayo_so_code
			WHERE sorr.sales_order_status='X' and RIGHT(sorr.customer_area,3) = @areacode

			update i 
				SET i.InvoiceStatus = sor.sales_order_status 
			select sor.sales_order_status from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw sor WITH (NOLOCK)
			INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderResult issor WITH (NOLOCK) on issor.ayo_so_code = sor.ayo_so_code 
			INNER JOIN SalesOrder so WITH (NOLOCK) on so.SalesOrderCode = issor.sales_order_code 
			INNER JOIN Invoice i WITH (NOLOCK) on i.Invoice_SalesOrderId = so.SalesOrderId 
			WHERE  so.SalesOrderStatus ='X' AND  RIGHT(issor.customer_area,3) = @areacode
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP INSERT ISMS SO RECEIPT INVOICE: ' + ERROR_MESSAGE();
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