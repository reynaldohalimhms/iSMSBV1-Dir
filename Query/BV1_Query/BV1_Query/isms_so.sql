use ISMSINTDB_ID;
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
				INSERT INTO iSMSBV1_SalesOrder_iSMS([SalesOrderId], [SalesOrderCode], [SalesOrder_BusnOperationSiteId], [SalesOrder_CustomerId], [SalesOrderDelivery_CustomerId], [SalesOrderBilling_CustomerId], [SalesOrderPaying_CustomerId], [SalesOrder_SalesTypeId], [SalesOrder_MovementTypeId], [SalesOrder_ContactId], [SalesOrderOrderDate], [SalesOrderDeliveryDate], [SalesOrderDeliveryType], [SalesOrderMinimumConfirmationPercentage], [SalesOrderMinimumDeliveryPercentage], [SalesOrderMinimumCreditPercentage], [SalesOrderIsMultipleShipment], [SalesOrderDiscountFor], [SalesOrderPriceListFor], [SalesOrderCreditLimitFrom], [SalesOrderDocumentCurrencyFrom], [SalesOrderReferenceNumber], [SalesOrderPaymentTermFrom], [SalesOrderLicenseDateFrom], [SalesOrderBlockCustomerFrom], [SalesOrder_CancellationReasonId], [SalesOrder_ReasonId], [SalesOrderOriginal_CurrencyId], [SalesOrderDocument_CurrencyId], [SalesOrderBase_CurrencyId], [SalesOrderSndBase_CurrencyId], [SalesOrder_PriceListId], [SalesOrder_PaymentTermId], [SalesOrderNetAmountDocCur], [SalesOrderNetAmountBasCur], [SalesOrderNetAmountSbsCur], [SalesOrder_VisitId], [SalesOrder_GroupInvoiceId], [SalesOrderStatus], [SalesOrderModUserId], [SalesOrderModDate], [SalesOrderDDMSiteId], [SalesOrderDDMBatch], [SalesOrderIsPostedToITrack], [SalesOrderIsPostedAfterCancellation], [SalesOrderConfirmationNumber], [SalesOrderIsRequestForCancellation], [SalesOrderConfirmationNumberBlockedCustomer], [SalesOrderIsBackOfficePreOrderSales], [SalesOrderDSDRevision], [SalesOrder_IpadOrderID], [SalesOrder_BookingID], [Ayo_SalesOrderCode])
				SELECT newid() AS SalesOrderID,
				CASE 
					WHEN ISNULL(sor.sales_order_code,'''') <> '''' THEN sor.sales_order_code
					ELSE CONCAT(RTRIM(RIGHT(so.customer_area,3)),FORMAT((rx.CodeNumberCounterCounter + 1) + (ROW_NUMBER() OVER(ORDER BY so.updated_at) -1),''0000000'')) 	
				END SalesOrderCode,
				position.PositionSupplier_BusnOperationSiteId AS SalesOrder_BusnOperationSiteId, 
				CAST(customer.customerid AS UNIQUEIDENTIFIER) AS SalesOrder_CustomerId, 
				CAST(customer.customerid AS UNIQUEIDENTIFIER) AS SalesOrderDelivery_CustomerId, 
				CAST(customer.customerid AS UNIQUEIDENTIFIER) AS SalesOrderBilling_CustomerId, 
				CAST(customer.customerid AS UNIQUEIDENTIFIER) AS SalesOrderPaying_CustomerId, 
				CAST(st.SalesTypeId AS UNIQUEIDENTIFIER) SalesOrder_SalesTypeId, 
				CAST(''5480E8CE-F7FB-475A-95E7-CFA0CA387F22'' AS UNIQUEIDENTIFIER) AS SalesOrder_MovementTypeId, 
				CAST(Contact.ContactID AS uniqueidentifier) AS SalesOrder_ContactId, so.sales_order_date AS SalesOrderOrderDate, 
				so.delivery_date  AS SalesOrderDeliveryDate, 
				'''' AS SalesOrderDeliveryType, 0 AS SalesOrderMinimumConfirmationPercentage, 
				100 AS SalesOrderMinimumDeliveryPercentage, 
				0 AS SalesOrderMinimumCreditPercentage, 
				0 AS SalesOrderIsMultipleShipment, 
				''O'' AS SalesOrderDiscountFor, 
				''O'' AS SalesOrderPriceListFor, ''P'' AS SalesOrderCreditLimitFrom,
				''O'' AS SalesOrderDocumentCurrencyFrom, 
				ISNULL(so.ayo_so_code, ''AYO'') AS SalesOrderReferenceNumber, 
				NULL AS SalesOrderPaymentTermFrom, ''O'' AS SalesOrderLicenseDateFrom, 
				''P'' AS SalesOrderBlockCustomerFrom, 
				CAST(cr.CancellationReasonId AS UNIQUEIDENTIFIER) AS SalesOrder_CancellationReasonId,
				NULL AS SalesOrder_ReasonId, 
				CAST(''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS UNIQUEIDENTIFIER) AS SalesOrderOriginal_CurrencyId,
				CAST(''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS UNIQUEIDENTIFIER) AS SalesOrderDocument_CurrencyId, 
				CAST(''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS UNIQUEIDENTIFIER) AS SalesOrderBase_CurrencyId, 
				CAST(''512D0796-EBB6-47A9-9C21-B58DD22E7041'' AS UNIQUEIDENTIFIER) AS SalesOrderSndBase_CurrencyId,
				CAST(PriceList.PriceListId AS UNIQUEIDENTIFIER) AS SalesOrder_PriceListId,
				NULL AS SalesOrder_PaymentTermId, 
				so.sales_order_net_amount AS SalesOrderNetAmountDocCur, 
				so.sales_order_net_amount AS SalesOrderNetAmountBasCur,';
				SET @query_tmp2 = '
				so.sales_order_net_amount AS SalesOrderNetAmountSbsCur, 
				NULL AS SalesOrder_VisitId, 
				NULL AS SalesOrder_GroupInvoiceId, 
				so.sales_order_status AS SalesOrderStatus, 
				CAST(''EA8DA450-4564-4359-9D08-DCDB3591AD16'' AS UNIQUEIDENTIFIER) AS SalesOrderModUserId, 
				getdate() AS SalesOrderModDate, ddm.SiteInfo_DDMSiteId AS SalesOrderDDMSiteId,
				ddm.SiteInfoDDMBatch AS SalesOrderDDMBatch, 
				0 AS SalesOrderIsPostedToITrack, 0 AS SalesOrderIsPostedAfterCancellation, 
				'''' AS SalesOrderConfirmationNumber, 0 AS SalesOrderIsRequestForCancellation, so.confirmation_no_block_customer AS SalesOrderConfirmationNumberBlockedCustomer, 
				0 AS SalesOrderIsBackOfficePreOrderSales, 0 AS SalesOrderDSDRevision, 
				NULL AS SalesOrder_iPADOrderID,
				so.sales_order_booking_id SalesOrder_BookingID, 
				so.ayo_so_code Ayo_SalesOrderCode
				FROM ['+@dblink+'].'+@dbname+'.dbo.Position
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.PositionGeoTreeArea ON Position.PositionId = PositionGeoTreeArea.PositionGeoTreeArea_PositionId
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw so
				LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult sor on sor.ayo_so_code = so.ayo_so_code
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.Customer ON Customer.CustomerCode = so.customer_code 
				INNER JOIN ['+@dblink+'].'+@dbname+'.dbo.CustomerGeoTreeArea ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId 
				LEFT JOIN ['+@dblink+'].'+@dbname+'.dbo.CancellationReason cr on rtrim(cr.CancellationReasonDescription) = so.cancellation_reason'
				SET @query_tmp3 = '
				CROSS APPLY (
					SELECT
					CodeNumberCounterCounter,
					CodeNumberCounterDigitCount
					FROM ['+@dblink+'].'+@dbname+'.dbo.CodeNumberCounter c
					WITH (ROWLOCK)  where c.CodeNumberCounterCode=''salesorder''
				) rx
				CROSS APPLY (
					select top 1 SalesTypeId from ['+@dblink+'].'+@dbname+'.dbo.SalesType WHERE RTRIM(SalesType.SalesTypeCode) = RTRIM(so.sales_type) 
				) st
				CROSS APPLY (
					SELECT TOP 1 Customer.CustomerID, PriceList.PriceListId
					FROM ['+@dblink+'].'+@dbname+'.dbo.PriceList where Pricelistcode = so.price_list_code
				) AS PriceList
				CROSS APPLY ( SELECT TOP 1 ContactId FROM ['+@dblink+'].'+@dbname+'.dbo.Contact	WHERE Customer.CustomerId = Contact_CustomerId	ORDER BY convert(INT, ContactCode) ASC	) Contact
				CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM ['+@dblink+'].'+@dbname+'.dbo.SiteInfo WHERE RIGHT(SiteInfoDDMSiteDescription,3) = ''' + @areacode + ''') ddm
				WHERE CustomerGeoTreeArea_GeoTreeId = CAST(''EBCFD9D8-F9D0-4677-B101-FE1C43F4E78E'' AS UNIQUEIDENTIFIER)
				AND RIGHT(so.customer_area,3)= ''' + @areacode + '''';
				
				PRINT CONCAT(@query_tmp1 ,@query_tmp2,@query_tmp3,CHAR(13) + CHAR(10))
				exec (@query_tmp1+@query_tmp2+@query_tmp3);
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