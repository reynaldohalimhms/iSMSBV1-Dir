
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON 

--use SMSIndonesia_SUB_PRD
--declare @areacode nvarchar(10) = 'SLSBES'

declare @areacode nvarchar(10) = '$(AreaCode)'
DECLARE @batchid UNIQUEIDENTIFIER
DECLARE @result NVARCHAR(500)

DECLARE curbatchid CURSOR STATIC 
FOR
SELECT DISTINCT batchid
FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundInvoice
WHERE AreaCode = @areacode
and Status = 'V' and convert(date,createddate) >= convert(date,getdate()-7)

OPEN curbatchid

FETCH NEXT FROM curbatchid INTO @batchid

WHILE @@fetch_status = 0
BEGIN
	RETRY:
	BEGIN TRANSACTION
	BEGIN TRY

		IF OBJECT_ID('tempdb..#tempSO') IS NOT NULL
			DROP TABLE #tempSO

		IF OBJECT_ID('tempdb..#tempInvoiceCode') IS NOT NULL
			DROP TABLE #tempInvoiceCode

		SELECT AYO2ISMSInboundInvoice.batchid
			,AYO2ISMSInboundInvoice.id
			,AYO2ISMSInboundInvoice.[ISMS Code]
			,AYO2ISMSInboundInvoice.AreaCode
			,AYO2ISMSInboundInvoice.SalesOrder_StockBookingID
			,AYO2ISMSInboundInvoice.invoice_number
			,AYO2ISMSInboundInvoice.created_at
			,AYO2ISMSInboundInvoice.Delivery_date
			,AYO2ISMSInboundInvoice.product_code
			,SUM(AYO2ISMSInboundInvoice.amount) amount
			,AYO2ISMSInboundInvoice.Price
			,SUM(AYO2ISMSInboundInvoice.total_price) total_price
			,AYO2ISMSInboundInvoice.ProductReturnID
			,AYO2ISMSInboundInvoice.Productreturnamountallocated
			,AYO2ISMSInboundInvoice.STATUS
			,AYO2ISMSInboundPayment.payment_method
			,AYO2ISMSInboundInvoice.Order_BookingID
			,AYO2ISMSInboundInvoice.due_date
			,AYO2ISMSInboundInvoice.total_vat
			,AYO2ISMSInboundInvoice.SORef
		INTO [#tempSO]
		FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundInvoice
		LEFT JOIN ISMSINTDB_ID.dbo.AYO2ISMSInboundPayment ON AYO2ISMSInboundInvoice.id = AYO2ISMSInboundPayment.id
		WHERE (
				RIGHT(RTRIM(AYO2ISMSInboundInvoice.AreaCode), 3) = (
					SELECT RIGHT(RTRIM(SiteInfoDDMSiteDescription), 3) AS Expr1
					FROM SiteInfo
					)
				)
			AND (AYO2ISMSInboundInvoice.STATUS = 'V')
			AND (AYO2ISMSInboundInvoice.AyoStatus = 'diproses')
			AND (AYO2ISMSInboundInvoice.batchid = @batchid)
			AND AYO2ISMSInboundPayment.AyoStatus = 'diproses'
		GROUP BY AYO2ISMSInboundInvoice.batchid
			,AYO2ISMSInboundInvoice.id
			,AYO2ISMSInboundInvoice.[ISMS Code]
			,AYO2ISMSInboundInvoice.AreaCode
			,AYO2ISMSInboundInvoice.SalesOrder_StockBookingID
			,AYO2ISMSInboundInvoice.invoice_number
			,AYO2ISMSInboundInvoice.created_at
			,AYO2ISMSInboundInvoice.Delivery_date
			,AYO2ISMSInboundInvoice.product_code			
			,AYO2ISMSInboundInvoice.Price			
			,AYO2ISMSInboundInvoice.ProductReturnID
			,AYO2ISMSInboundInvoice.Productreturnamountallocated
			,AYO2ISMSInboundInvoice.STATUS
			,AYO2ISMSInboundPayment.payment_method
			,AYO2ISMSInboundInvoice.Order_BookingID
			,AYO2ISMSInboundInvoice.due_date
			,AYO2ISMSInboundInvoice.total_vat
			,AYO2ISMSInboundInvoice.SORef

		CREATE TABLE #tempInvoiceCode (
			CodeNumberCounterId UNIQUEIDENTIFIER
			,CodeNumberCounterCode NVARCHAR(64)
			,CodeNumberCounterCounter BIGINT
			,CodeNumberCounterDigitCount INT
			,CodeNumberCounterModUserId UNIQUEIDENTIFIER
			,CodeNumberCounterModDate DATETIME
			)

		DECLARE @OrigValueWithPadding NVARCHAR(12)
		DECLARE @DDMSiteAutoCodePrefix NVARCHAR(12)
		DECLARE @OrigValue INT
		DECLARE @Length INT
		DECLARE @currDDMSite UNIQUEIDENTIFIER = (
				SELECT SiteInfo_DDMSiteId
				FROM SiteInfo
				)
		DECLARE @currDDMBatch INT = (
				SELECT SiteInfoDDMBatch
				FROM SiteInfo
				) --Get Customer cluster
		DECLARE @CustomerTypeCode NVARCHAR(24)
		DECLARE @SORef nvarchar(10)

		SELECT @CustomerTypeCode = dbo.CustomerType.CustomerTypeCode, @SORef = [#tempSO].SORef
		FROM dbo.Customer
		INNER JOIN dbo.CustomerType ON dbo.Customer.Customer_CustomerTypeId = dbo.CustomerType.CustomerTypeId
		INNER JOIN [#tempSO] ON customer.customercode = [#tempSO].[ISMS Code]

		BEGIN --[Generate SalesOrder]
			INSERT INTO #tempInvoiceCode
			EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'SALESORDER'
				,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'

			SET @OrigValueWithPadding = ''

			SELECT @OrigValue = CodeNumberCounterCounter
				,@Length = CodeNumberCounterDigitCount
			FROM #tempInvoiceCode

			IF (LEN(@OrigValue) >= @Length)
			BEGIN
				SET @OrigValueWithPadding = CAST((@OrigValue) AS VARCHAR)
			END
			ELSE
			BEGIN
				SET @OrigValueWithPadding = REPLICATE('0', @Length - LEN(@OrigValue)) + CAST((@OrigValue) AS VARCHAR)
			END

			SELECT @DDMSiteAutoCodePrefix = DDMSiteAutoCodePrefix
			FROM SiteInfo
			INNER JOIN DDMSite ON SiteInfo_DDMSiteId = DDMSiteId

			DECLARE @SalesTypeID UNIQUEIDENTIFIER --select * from salesorder
				--select * from #tempSO

			INSERT INTO salesorder (
				SalesOrderId
				,SalesOrderCode
				,SalesOrder_BusnOperationSiteId
				,SalesOrder_CustomerId
				,SalesOrderDelivery_CustomerId
				,SalesOrderBilling_CustomerId
				,SalesOrderPaying_CustomerId
				,SalesOrder_SalesTypeId
				,SalesOrder_MovementTypeId
				,SalesOrder_ContactId
				,SalesOrderOrderDate
				,SalesOrderDeliveryDate
				,SalesOrderDeliveryType
				,SalesOrderMinimumConfirmationPercentage
				,SalesOrderMinimumDeliveryPercentage
				,SalesOrderMinimumCreditPercentage
				,SalesOrderIsMultipleShipment
				,SalesOrderDiscountFor
				,SalesOrderPriceListFor
				,SalesOrderCreditLimitFrom
				,SalesOrderDocumentCurrencyFrom
				,SalesOrderReferenceNumber
				,SalesOrderPaymentTermFrom
				,SalesOrderLicenseDateFrom
				,SalesOrderBlockCustomerFrom
				,SalesOrder_CancellationReasonId
				,SalesOrder_ReasonId
				,SalesOrderOriginal_CurrencyId
				,SalesOrderDocument_CurrencyId
				,SalesOrderBase_CurrencyId
				,SalesOrderSndBase_CurrencyId
				,SalesOrder_PriceListId
				,SalesOrder_PaymentTermId
				,SalesOrderNetAmountDocCur
				,SalesOrderNetAmountBasCur
				,SalesOrderNetAmountSbsCur
				,SalesOrder_VisitId
				,SalesOrder_GroupInvoiceId
				,SalesOrderStatus
				,SalesOrderModUserId
				,SalesOrderModDate
				,SalesOrderDDMSiteId
				,SalesOrderDDMBatch
				,SalesOrderIsPostedToITrack
				,SalesOrderIsPostedAfterCancellation
				,SalesOrderConfirmationNumber
				,SalesOrderIsRequestForCancellation
				,SalesOrderConfirmationNumberBlockedCustomer
				,SalesOrderIsBackOfficePreOrderSales
				,SalesOrderDSDRevision
				,SalesOrder_BookingID
				,SalesOrder_iPADOrderID
				)
			SELECT DISTINCT batchid AS SalesOrderID
				,LTRIM(RTRIM(@DDMSiteAutoCodePrefix)) + LTRIM(RTRIM(@OrigValueWithPadding)) AS SalesOrderCode
				,position.PositionSupplier_BusnOperationSiteId AS SalesOrder_BusnOperationSiteId
				,customer.customerid AS SalesOrder_CustomerId
				,customer.customerid AS SalesOrderDelivery_CustomerId
				,customer.customerid AS SalesOrderBilling_CustomerId
				,customer.customerid AS SalesOrderPaying_CustomerId
				,CASE 
					WHEN isnull(PaymentFormIsCredit, '0') = 0
						THEN '611DFBF9-EFB4-42FE-8017-6E115F023FD5'
					WHEN isnull(PaymentFormIsCredit, '0') = 1
						THEN '036EB482-8CF9-445E-8B20-0DC4F0F9B10A'
					END AS SalesOrder_SalesTypeId
				,'5480E8CE-F7FB-475A-95E7-CFA0CA387F22' AS SalesOrder_MovementTypeId
				,Contact.ContactID AS SalesOrder_ContactId
				,[#tempSO].created_at AS SalesOrderOrderDate
				,[#tempSO].Delivery_Date AS SalesOrderDeliveryDate
				,'' AS SalesOrderDeliveryType
				,0 AS SalesOrderMinimumConfirmationPercentage
				,100 AS SalesOrderMinimumDeliveryPercentage
				,0 AS SalesOrderMinimumCreditPercentage
				,1 AS SalesOrderIsMultipleShipment
				,'O' AS SalesOrderDiscountFor
				,'O' AS SalesOrderPriceListFor
				,'P' AS SalesOrderCreditLimitFrom
				,'O' AS SalesOrderDocumentCurrencyFrom
				,ISNULL([#tempSO].SORef,'AYO') AS SalesOrderReferenceNumber
				,NULL AS SalesOrderPaymentTermFrom
				,'O' AS SalesOrderLicenseDateFrom
				,'P' AS SalesOrderBlockCustomerFrom
				,NULL AS SalesOrder_CancellationReasonId
				,NULL AS SalesOrder_ReasonId
				,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS SalesOrderOriginal_CurrencyId
				,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS SalesOrderDocument_CurrencyId
				,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS SalesOrderBase_CurrencyId
				,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS SalesOrderSndBase_CurrencyId
				,PriceList.PriceListId AS SalesOrder_PriceListId
				,NULL AS SalesOrder_PaymentTermId
				,0 AS SalesOrderNetAmountDocCur
				,0 AS SalesOrderNetAmountBasCur
				,0 AS SalesOrderNetAmountSbsCur
				,NULL AS SalesOrder_VisitId
				,NULL AS SalesOrder_GroupInvoiceId
				,CASE 
					WHEN SORef IS NULL THEN 'S' -- shipped for AYO SFP
					ELSE
						CASE WHEN @CustomerTypeCode IN (
								'LAMPHOP'
								,'GT'
								)
							THEN 'E'
						ELSE 'C'
						END 
					END AS SalesOrderStatus
				,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderModUserId
				,getdate() AS SalesOrderModDate
				,@currDDMSite AS SalesOrderDDMSiteId
				,@currDDMBatch AS SalesOrderDDMBatch
				,0 AS SalesOrderIsPostedToITrack
				,0 AS SalesOrderIsPostedAfterCancellation
				,'' AS SalesOrderConfirmationNumber
				,0 AS SalesOrderIsRequestForCancellation
				,NULL AS SalesOrderConfirmationNumberBlockedCustomer
				,0 AS SalesOrderIsBackOfficePreOrderSales
				,0 AS SalesOrderDSDRevision
				,[#tempSO].Order_BookingID
				,NULL AS SalesOrder_iPADOrderID
			FROM Position
			INNER JOIN PositionGeoTreeArea ON Position.PositionId = PositionGeoTreeArea.PositionGeoTreeArea_PositionId
			INNER JOIN [#tempSO]
			RIGHT JOIN paymentform ON (paymentform.PaymentFormCode = [#tempSO].payment_method OR paymentform.PaymentFormCode = [#tempSO].payment_method)
			INNER JOIN Customer ON Customer.CustomerCode = [#tempSO].[ISMS Code]
			INNER JOIN CustomerGeoTreeArea ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId CROSS APPLY (
				SELECT TOP 1 Customer.CustomerID
					,PriceList.PriceListId
				FROM PriceList
				INNER JOIN PriceCategoryPriceList ON PriceList.PriceListId = PriceCategoryPriceList.PriceCategoryPriceList_PriceListId
				INNER JOIN Customer ON PriceCategoryPriceList.PriceCategoryPriceList_PriceCategoryTypeId = Customer.Customer_PriceCategoryTypeId
				WHERE (Customer.CustomerCode = [#tempSO].[ISMS Code])
					AND priceliststatus = 'F'
					AND convert(DATE, pricelistDate) <= convert(DATE, [#tempSO].delivery_date)
				ORDER BY pricelistdate DESC
				) AS PriceList
			CROSS APPLY (
				select top 1 ContactId from Contact where Customer.CustomerId = Contact_CustomerId
				order by convert(int,ContactCode) asc
			) Contact
			where CustomerGeoTreeArea_GeoTreeId = 'EBCFD9D8-F9D0-4677-B101-FE1C43F4E78E'

			INSERT INTO SalesOrderStatusLog (
				SalesOrderStatusLogId
				,SalesOrderStatusLogStatus
				,SalesOrderStatusLog_SalesOrderId
				,SalesOrderStatusLogModUserId
				,SalesOrderStatusLogModDate
				,SalesOrderStatusLogDDMSiteId
				,SalesOrderStatusLogDDMBatch
				)
			SELECT newid() AS SalesOrderStatusLogId
				,*
			FROM (
				SELECT DISTINCT STATE AS SalesOrderStatusLogStatus
					,SalesOrder.SalesOrderId AS SalesOrderStatusLog_SalesOrderId
					,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderStatusLogModUserId
					,ModDate AS SalesOrderStatusLogModDate
					,SalesOrder.SalesOrderDDMSiteId AS SalesOrderStatusLogDDMSiteId
					,SalesOrder.SalesOrderDDMBatch AS SalesOrderStatusLogDDMBatch
				FROM [#tempSO]
				CROSS JOIN (
					SELECT 'O' STATE
						,getdate() ModDate
					
					UNION
					
					SELECT 'C'
						,dateadd(s, 1, getdate()) ModDate
					
					UNION
					
					SELECT 'S'
						,dateadd(s, 2, getdate()) ModDate
					
					UNION
					
					SELECT 'E'
						,dateadd(s, 3, getdate()) ModDate
					) STATUS
				INNER JOIN SalesOrder ON SalesOrder.SalesOrderId = [#tempSO].batchid
				) x
			WHERE (
					@CustomerTypeCode IN (
						'GT'
						,'LAMPHOP'
						)
					AND salesOrderStatusLogStatus IN (
						'O'
						,'C'
						,'S'
						,'E'
						)
					AND @SORef IS NOT NULL
					)
				OR (
					@CustomerTypeCode NOT IN (
						'GT'
						,'LAMPHOP'
						)
					AND salesOrderStatusLogStatus IN (
						'O'
						,'C'
						)
					AND @SORef IS NOT NULL
					)
				OR (
					@SORef IS NULL 
					AND salesOrderStatusLogStatus IN (
						 'O'
						,'C'
						,'S')
					)
				
					
					--Update salesorderstatus for firing trigger [trg_AutoCompleteSO]

			UPDATE salesorder
			SET salesorderstatus = 'C'
			WHERE salesorderid IN (
					SELECT TOP 1 batchid
					FROM [#tempSO]
					)
				AND salesorderstatus = 'C'
		END --[Generate SalesOrder]
		
		BEGIN --[Generate SalesOrderProduct]
			INSERT INTO SalesOrderProduct (
				SalesOrderProductId
				,SalesOrderProduct_SalesOrderProductId
				,SalesOrderProduct_SalesOrderId
				,SalesOrderProduct_ProductConversionRuleId
				,SalesOrderProductQuantity
				,SalesOrderProductRemainingQuantity
				,SalesOrderProductGrossAmountDocCur
				,SalesOrderProductGrossAmountBasCur
				,SalesOrderProductGrossAmountSbsCur
				,SalesOrderProductGrossAmountOrgCur
				,SalesOrderProductNetAmountDocCur
				,SalesOrderProductNetAmountBasCur
				,SalesOrderProductNetAmountSbsCur
				,SalesOrderProductNetAmountOrgCur
				,SalesOrderProductIsFreeItem
				,SalesOrderProduct_DiscountId
				,SalesOrderProductModUserId
				,SalesOrderProductModDate
				,SalesOrderProductDDMSiteId
				,SalesOrderProductDDMBatch
				)
			SELECT NEWID() AS SalesOrderProductId
				,NULL AS SalesOrderProduct_SalesOrderProductId
				,SalesOrder.SalesOrderid AS SalesOrderProduct_SalesOrderId
				,ProductConversionRule.ProductConversionRuleId AS SalesOrderProduct_ProductConversionRuleId
				,[#tempSO].amount AS SalesOrderProductQuantity
				,[#tempSO].amount AS SalesOrderProductRemainingQuantity
				,[#tempSO].amount * PricelistProduct.PricelistProductPrice AS SalesOrderProductGrossAmountDocCur
				,[#tempSO].amount * PricelistProduct.PricelistProductPrice AS SalesOrderProductGrossAmountBasCur
				,[#tempSO].amount * PricelistProduct.PricelistProductPrice AS SalesOrderProductGrossAmountSbsCur
				,[#tempSO].amount * PricelistProduct.PricelistProductPrice AS SalesOrderProductGrossAmountOrgCur				
				,[#tempSO].total_price+[#tempSO].total_vat AS SalesOrderProductNetAmountDocCur
				,[#tempSO].total_price+[#tempSO].total_vat AS SalesOrderProductNetAmountBasCur
				,[#tempSO].total_price+[#tempSO].total_vat AS SalesOrderProductNetAmountSbsCur
				,[#tempSO].total_price+[#tempSO].total_vat AS SalesOrderProductNetAmountOrgCur
				,0 AS SalesOrderProductIsFreeItem
				,NULL AS SalesOrderProduct_DiscountId
				,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderProductModUserId
				,getdate() AS SalesOrderProductModDate
				,SalesOrderDDMSiteId AS SalesOrderProductDDMSiteId
				,SalesOrderDDMBatch AS SalesOrderProductDDMSiteId
			FROM Product
			INNER JOIN ProductConversionRule ON Product.ProductId = ProductConversionRule.ProductConversionRule_ProductId
			INNER JOIN [#tempSO] ON Product.ProductSRCCode = [#tempSO].Product_code
			INNER JOIN SalesOrder ON SalesOrder.SalesOrderId = [#tempSO].batchid
			INNER JOIN UnitOfMeasure ON ProductConversionRule.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId
				AND UnitOfMeasureCode = 'PACK'
			INNER JOIN PriceListProduct ON ProductConversionRule.ProductConversionRuleId = PriceListProduct.PriceListProduct_ProductConversionRuleId
				AND PriceListProduct.PriceListProduct_PriceListId = SalesOrder.SalesOrder_PriceListId

			UPDATE SalesOrder
			SET SalesOrderNetAmountDocCur = h.SalesOrderNetAmountDocCur
				,SalesOrderNetAmountBasCur = h.SalesOrderNetAmountDocCur
				,SalesOrderNetAmountSbsCur = h.SalesOrderNetAmountDocCur
			FROM (
				SELECT sum(SalesOrderProductNetAmountDocCur) AS SalesOrderNetAmountDocCur
				FROM SalesOrderProduct WITH (NOLOCK)
				INNER JOIN SalesOrder WITH (NOLOCK) ON SalesOrder.SalesOrderID = SalesOrderProduct_SalesOrderId
				WHERE SalesOrderId = (
						SELECT DISTINCT TOP 1 batchid
						FROM [#tempSO]
						)
				) h
			WHERE SalesOrderId = @batchid

			UPDATE customer
			SET CustomerTotalConfirmedSalesOrder = CustomerTotalConfirmedSalesOrder + SalesOrderNetAmountDocCur
			FROM customer
			INNER JOIN salesorder ON salesorder.SalesOrder_CustomerId = customer.customerId
			WHERE salesorderstatus IN ('C','S')
				AND salesOrderId = @batchid
		END --[Generate SalesOrderProduct]

		BEGIN --[Generate INVOICE]
			TRUNCATE TABLE #tempInvoiceCode

			INSERT INTO #tempInvoiceCode
			EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'INVOICE'
				,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'

			SET @OrigValueWithPadding = ''

			SELECT @OrigValue = CodeNumberCounterCounter
				,@Length = CodeNumberCounterDigitCount
			FROM #tempInvoiceCode

			IF (LEN(@OrigValue) >= @Length)
			BEGIN
				SET @OrigValueWithPadding = CAST((@OrigValue) AS VARCHAR)
			END
			ELSE
			BEGIN
				SET @OrigValueWithPadding = REPLICATE('0', @Length - LEN(@OrigValue)) + CAST((@OrigValue) AS VARCHAR)
			END

			INSERT INTO invoice (
				InvoiceId
				,InvoiceCode
				,InvoiceIssueDate
				,InvoiceLegalNumber
				,Invoice_SalesOrderId
				,Invoice_BusnOperationSiteId
				,InvoiceDocumentCurrency_CurrencyId
				,InvoiceNetAmountDocCur
				,InvoiceOutStandingAmountDocCur
				,InvoiceBaseCurrency_CurrencyId
				,InvoiceNetAmountBasCur
				,InvoiceOriginal_CurrencyId
				,InvoiceSecondaryBase_CurrencyId
				,InvoiceNetAmountSbsCur
				,Invoice_SalesTypeId
				,InvoiceBilling_CustomerId
				,InvoicePaying_CustomerId
				,Invoice_PriceListId
				,InvoicePosted
				,InvoicePrinted
				,Invoice_CancellationReasonId
				,InvoiceSalesOrderCopy
				,InvoiceDueDate
				,InvoiceAutoNumber
				,InvoiceSkipLegalNumber
				,InvoicePrefixCounter
				,InvoicePositionSpecificCounter
				,InvoiceIsGroupInvoice
				,InvoiceStatus
				,InvoiceModUserId
				,InvoiceModDate
				,InvoiceDDMSiteId
				,InvoiceDDMBatch
				,InvoiceNumberOfPrints
				,InvoiceCustomerNameInTaxID
				,InvoiceCustomerAddressInTaxID
				,InvoiceCustomerEmailAddress
				,InvoiceCustomerIsPKP
				,InvoiceTaxNumber
				,InvoiceCustomerTaxNumber
				)
			SELECT newid() AS InvoiceId
				,x.*
			FROM (
				SELECT DISTINCT LTRIM(RTRIM(@DDMSiteAutoCodePrefix)) + LTRIM(RTRIM(@OrigValueWithPadding)) AS InvoiceCode
					,SalesOrder.SalesOrderDeliveryDate AS InvoiceIssueDate
					,'AYOINV' + rtrim(Position.PositionCode) AS InvoiceLegalNumber
					,salesorder.salesorderId AS Invoice_SalesOrderId
					,SalesOrder_BusnOperationSiteId AS Invoice_BusnOperationSiteId
					,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceDocumentCurrency_CurrencyId
					,SalesOrder.SalesOrderNetAmountDocCur AS InvoiceNetAmountDocCur
					,SalesOrder.SalesOrderNetAmountDocCur AS InvoiceOutStandingAmountDocCur
					,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceBaseCurrency_CurrencyId
					,SalesOrder.SalesOrderNetAmountDocCur AS InvoiceNetAmountBasCur
					,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceOriginal_CurrencyId
					,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceSecondaryBase_CurrencyId
					,SalesOrder.SalesOrderNetAmountDocCur AS InvoiceNetAmountSbsCur
					,SalesOrder.SalesOrder_SalesTypeId AS Invoice_SalesTypeId
					,SalesOrder.SalesOrder_CustomerId AS InvoiceBilling_CustomerId
					,SalesOrder.SalesOrder_CustomerId AS InvoicePaying_CustomerId
					,Salesorder.SalesOrder_PriceListId AS Invoice_PriceListId
					,0 AS InvoicePosted
					,1 AS InvoicePrinted
					,NULL AS Invoice_CancellationReasonId
					,1 AS InvoiceSalesOrderCopy
					,[#tempSO].due_date AS InvoiceDueDate
					,1 AS InvoiceAutoNumber
					,0 AS InvoiceSkipLegalNumber
					,1 AS InvoicePrefixCounter
					,1 AS InvoicePositionSpecificCounter
					,1 AS InvoiceIsGroupInvoice
					,CASE 
						WHEN SORef IS NULL THEN 'O'
						ELSE 
							CASE WHEN @CustomerTypeCode IN (
									'LAMPHOP'
									,'GT'
									) THEN 'I'
							ELSE 'C'
							END
						END AS InvoiceStatus
					,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS InvoiceModUserId
					,getdate() AS InvoiceModDate
					,SalesOrder.SalesOrderDDMSiteId AS InvoiceDDMSiteId
					,Salesorder.SalesOrderDDMBatch AS InvoiceDDMBatch
					,1 AS InvoiceNumberOfPrints
					,'' AS InvoiceCustomerNameInTaxID
					,'' AS InvoiceCustomerAddressInTaxID
					,'' AS InvoiceCustomerEmailAddress
					,Customer.CustomerIsPKP AS InvoiceCustomerIsPKP
					,'' AS InvoiceTaxNumber
					,Customer.CustomerTaxNumber AS InvoiceCustomerTaxNumber
				FROM SalesOrder
				INNER JOIN [#tempSO] ON SalesOrder.SalesOrderId = [#tempSO].batchid
				INNER JOIN Customer ON Customer.CustomerId = SalesOrder.SalesOrder_CustomerId
				INNER JOIN CustomerGeoTreeArea ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
				INNER JOIN PositionGeoTreeArea ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
				INNER JOIN Position ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId
				where CustomerGeoTreeArea_GeoTreeId = 'EBCFD9D8-F9D0-4677-B101-FE1C43F4E78E'
				) x

			-- Test Deadlock Fixing
			UPDATE ismsintdb_id.dbo.AYO2ISMSInboundInvoice
			SET InvoiceCode = LTRIM(RTRIM(@DDMSiteAutoCodePrefix)) + LTRIM(RTRIM(@OrigValueWithPadding)), modifieddate = GETDATE()
			WHERE right(rtrim(areacode), 3) = (
					SELECT right(rtrim(SiteInfoDDMSiteDescription), 3)
					FROM siteinfo
					)
				AND batchid = @batchid

			TRUNCATE TABLE #tempInvoiceCode

			DECLARE @CodeNumberCounterCode NVARCHAR(24) = (
					SELECT DISTINCT TOP 1 InvoiceLegalNumber
					FROM Invoice
					INNER JOIN [#tempSO] ON Invoice.Invoice_SalesOrderId = [#tempSO].batchid
					)

			IF NOT EXISTS (
					SELECT 'a'
					FROM codenumbercounter
					WHERE codenumbercountercode = @CodeNumberCounterCode
					)
			BEGIN
				declare @tempcodenumber TABLE (
					CodeNumberCounterId uniqueidentifier
				)
				insert into @tempcodenumber EXEC [CreateCodeNumberCounter] @CodeNumberCounterCode = @CodeNumberCounterCode
					,@CodeNumberCounterCounter = 0
					,@CodeNumberCounterDigitCode = 7
					,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			END

			INSERT INTO #tempInvoiceCode
			EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = @CodeNumberCounterCode
				,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'

			SET @OrigValueWithPadding = ''

			SELECT @OrigValue = CodeNumberCounterCounter
				,@Length = 6
			FROM #tempInvoiceCode

			IF (LEN(@OrigValue) >= @Length)
			BEGIN
				SET @OrigValueWithPadding = CAST((@OrigValue) AS VARCHAR)
			END
			ELSE
			BEGIN
				SET @OrigValueWithPadding = REPLICATE('0', @Length - LEN(@OrigValue)) + CAST((@OrigValue) AS VARCHAR)
			END

			UPDATE Invoice
			SET InvoiceLegalNumber = 'A' + RTRIM(position.positioncode) + '-' + LTRIM(RTRIM(@OrigValueWithPadding))
			FROM Invoice
			INNER JOIN [#tempSO] ON Invoice.Invoice_SalesOrderId = [#tempSO].batchid
			INNER JOIN Customer ON Customer.CustomerCode = [#tempSO].[ISMS Code]
			INNER JOIN CustomerGeoTreeArea ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId and CustomerGeoTreeArea_GeoTreeId = 'EBCFD9D8-F9D0-4677-B101-FE1C43F4E78E'
			INNER JOIN PositionGeoTreeArea
			INNER JOIN Position ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId

			INSERT INTO invoicestatuslog (
				InvoiceStatusLogId
				,InvoiceStatusLogStatus
				,InvoiceStatusLog_InvoiceId
				,InvoiceStatusLog_GroupInvoiceId
				,InvoiceStatusLogModUserId
				,InvoiceStatusLogModDate
				,InvoiceStatusLogDDMSiteId
				,InvoiceStatusLogDDMBatch
				)
			SELECT newid() AS InvoiceStatusLogId
				,STATUS.STATE AS InvoiceStatusLogStatus
				,invoice.invoiceid AS InvoiceStatusLog_InvoiceId
				,NULL AS InvoiceStatusLog_GroupInvoiceId
				,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS InvoiceStatusLogModUserId
				,STATUS.ModDate AS InvoiceStatusLogModDate
				,invoice.InvoiceDDMSiteId AS InvoiceStatusLogDDMSiteId
				,invoice.InvoiceDDMBatch AS InvoiceStatusLogDDMBatch
			FROM [#tempSO]
			INNER JOIN Invoice ON [#tempSO].batchid = Invoice.Invoice_SalesOrderId
			CROSS JOIN (
				SELECT 'O' STATE
					,getdate() ModDate
				
				UNION
				
				SELECT 'I'
					,dateadd(s, 1, getdate()) ModDate
				) STATUS
				WHERE (
					@CustomerTypeCode IN (
						'GT'
						,'LAMPHOP'
						) AND @SORef IS NOT NULL
					AND STATUS.STATE IN (
						'O'
						,'I'
						)
					)
				OR (
					@CustomerTypeCode NOT IN (
						'GT'
						,'LAMPHOP'
						) AND @SORef IS NOT NULL
					AND STATUS.STATE IN ('O')
					)
				OR (
					@SORef IS NULL AND STATUS.STATE IN ('O')
					)
		END --[Generate INVOICE]

		BEGIN --[Generate Movement]

				DECLARE @MovementProductListId UNIQUEIDENTIFIER = newid()

				INSERT INTO MovementProductList (
					MovementProductListId
					,MovementProductListModUserId
					,MovementProductListModDate
					,MovementProductListDDMSiteId
					,MovementProductListDDMBatch
					)
				SELECT @MovementProductListId AS MovementProductListId
					,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductListModUserId
					,getdate() AS MovementProductListModDate
					,@currDDMSite AS MovementProductListDDMSiteId
					,@currDDMBatch AS MovementProductListDDMBatch --CreateMovementProduct 

				INSERT INTO MovementProduct (
					MovementProductId
					,MovementProduct_ProductConversionRuleId
					,MovementProduct_MovementProductListId
					,MovementProductQuantity
					,MovementProductModUserId
					,MovementProductModDate
					,MovementProductDDMSiteId
					,MovementProductDDMBatch
					)
				SELECT DISTINCT newid() AS MovementProductId
					,ProductConversionRuleId AS MovementProduct_ProductConversionRuleId
					,@MovementProductListId AS MovementProduct_MovementProductListId
					,amount AS MovementProductQuantity
					,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductModUserId
					,getdate() AS MovementProductModDate
					,@currDDMSite AS MovementProductDDMSiteId
					,@currDDMBatch AS MovementProductDDMBatch
				FROM [#tempSO]
				INNER JOIN Product ON Product.ProductSRCCode = [#tempSO].product_code
				INNER JOIN ProductConversionRule ON Product.ProductId = ProductConversionRule.ProductConversionRule_ProductId
				INNER JOIN SalesOrder ON SalesOrder.SalesOrderId = [#tempSO].batchid
				INNER JOIN UnitOfMeasure ON ProductConversionRule.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId
					AND UnitOfMeasureCode = 'PACK' --MovementEndPointFrom 

				DECLARE @MovementFromEndPointIdO UNIQUEIDENTIFIER = newid()

				INSERT INTO MovementEndPoint (
					MovementEndPointId
					,MovementEndPointStockStatus
					,MovementEndPointType
					,MovementEndPoint_BusnOperationSiteId
					,MovementEndPoint_CustomerId
					,MovementEndPoint_EmployeeId
					,MovementEndPoint_LocationId
					,MovementEndPoint_JobFunctionId
					,MovementEndPoint_PositionId
					,MovementEndPoint_MovementProductListId
					,MovementEndPointModUserId
					,MovementEndPointModDate
					,MovementEndPointDDMSiteId
					,MovementEndPointDDMBatch
					)
				SELECT DISTINCT @MovementFromEndPointIdO AS MovementEndPointId
					,'O' AS MovementEndPointStockStatus
					,'B' AS MovementEndPointType
					,SalesOrder_BusnOperationSiteId AS MovementEndPoint_BusnOperationSiteId
					,NULL AS MovementEndPoint_CustomerId
					,NULL AS MovementEndPoint_EmployeeId
					,Location.LocationId AS MovementEndPoint_LocationId
					,NULL AS MovementEndPoint_JobFunctionId
					,NULL AS MovementEndPoint_PositionId
					,@MovementProductListId AS MovementEndPoint_MovementProductListId
					,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId
					,getdate() AS MovementEndPointModDate
					,@currDDMSite AS MovementEndPointDDMSiteId
					,@currDDMBatch AS MovementEndPointDDMBatch
				FROM #tempSO
				INNER JOIN SalesOrder ON SalesOrder.SalesOrderID = #tempSO.batchid
				INNER JOIN dbo.Location ON dbo.Location.Location_BusnOperationSiteId = SalesOrder.SalesOrder_BusnOperationSiteId
				INNER JOIN dbo.LocationType ON dbo.Location.Location_LocationTypeId = dbo.LocationType.LocationTypeId
					AND locationtypecode = 'MAIN        ' --MovementEndPointTo 

				DECLARE @MovementToEndPointIdO UNIQUEIDENTIFIER = newid()

				INSERT INTO MovementEndPoint (
					MovementEndPointId
					,MovementEndPointStockStatus
					,MovementEndPointType
					,MovementEndPoint_BusnOperationSiteId
					,MovementEndPoint_CustomerId
					,MovementEndPoint_EmployeeId
					,MovementEndPoint_LocationId
					,MovementEndPoint_JobFunctionId
					,MovementEndPoint_PositionId
					,MovementEndPoint_MovementProductListId
					,MovementEndPointModUserId
					,MovementEndPointModDate
					,MovementEndPointDDMSiteId
					,MovementEndPointDDMBatch
					)
				SELECT DISTINCT @MovementToEndPointIdO AS MovementEndPointId
					,'O' AS MovementEndPointStockStatus
					,'C' AS MovementEndPointType
					,NULL AS MovementEndPoint_BusnOperationSiteId
					,SalesOrder.SalesOrder_CustomerId AS MovementEndPoint_CustomerId
					,NULL AS MovementEndPoint_EmployeeId
					,NULL AS MovementEndPoint_LocationId
					,NULL AS MovementEndPoint_JobFunctionId
					,NULL AS MovementEndPoint_PositionId
					,@MovementProductListId AS MovementEndPoint_MovementProductListId
					,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId
					,getdate() AS MovementEndPointModDate
					,@currDDMSite AS MovementEndPointDDMSiteId
					,@currDDMBatch AS MovementEndPointDDMBatch
				FROM #tempSO
				INNER JOIN SalesOrder ON SalesOrder.SalesOrderId = #tempSO.batchid

				TRUNCATE TABLE #tempInvoiceCode

				INSERT INTO #tempInvoiceCode
				EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'MOVEMENT'
					,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'

				SET @OrigValueWithPadding = ''

				SELECT @OrigValue = CodeNumberCounterCounter
					,@Length = CodeNumberCounterDigitCount
				FROM #tempInvoiceCode

				IF (LEN(@OrigValue) >= @Length)
				BEGIN
					SET @OrigValueWithPadding = CAST((@OrigValue) AS VARCHAR)
				END
				ELSE
				BEGIN
					SET @OrigValueWithPadding = REPLICATE('0', @Length - LEN(@OrigValue)) + CAST((@OrigValue) AS VARCHAR)
				END

				INSERT INTO movement (
					MovementId
					,MovementCode
					,MovementDescription
					,MovementDate
					,MovementReason
					,MovementStatus
					,Movement_CancellationReasonId
					,MovementLegalNumber
					,Movement_MovementTypeId
					,MovementFrom_MovementEndPointId
					,MovementTo_MovementEndPointId
					,MovementRedirect_MovementEndPointId
					,Movement_TransportCompanyId
					,MovementTransportCompanyVehiclePlateNumber
					,MovementTransportCompanyDriverName
					,MovementTransportCompanyLicenceNumber
					,MovementTransportCompanyContractNumber
					,MovementFrom_JourneyId
					,MovementTo_JourneyId
					,Movement_SalesOrderId
					,Movement_PurchaseOrderId
					,Movement_ReconciliationId
					,MovementParent_MovementId
					,MovementPosted
					,MovementPrinted
					,MovementModUserId
					,MovementModDate
					,MovementDDMSiteId
					,MovementDDMBatch
					,MovementIsPostedToItrack
					,MovementIsPostedAfterCancellation
					)
				SELECT newid() AS MovementId
					,x.*
				FROM (
					SELECT DISTINCT LTRIM(RTRIM(@DDMSiteAutoCodePrefix)) + LTRIM(RTRIM(@OrigValueWithPadding)) AS MovementCode
						,'' AS MovementDescription
						,#tempSO.Delivery_date AS MovementDate
						,NULL AS MovementReason
						,'E' AS MovementStatus
						,NULL AS Movement_CancellationReasonId
						,NULL AS MovementLegalNumber
						,'5480E8CE-F7FB-475A-95E7-CFA0CA387F22' AS Movement_MovementTypeId
						,@MovementFromEndPointIdO MovementFrom_MovementEndPointId
						,@MovementToEndPointIdO MovementTo_MovementEndPointId
						,NULL AS MovementRedirect_MovementEndPointId
						,NULL AS Movement_TransportCompanyId
						,NULL AS MovementTransportCompanyVehiclePlateNumber
						,NULL AS MovementTransportCompanyDriverName
						,NULL AS MovementTransportCompanyLicenceNumber
						,NULL AS MovementTransportCompanyContractNumber
						,NULL AS MovementFrom_JourneyId
						,NULL AS MovementTo_JourneyId
						,#tempSO.batchid AS Movement_SalesOrderId
						,NULL AS Movement_PurchaseOrderId
						,NULL AS ovement_ReconciliationId
						,NULL AS MovementParent_MovementId
						,'0' AS MovementPosted
						,'0' AS MovementPrinted
						,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementModUserId
						,getdate() AS MovementModDate
						,@currDDMSite AS MovementDDMSiteId
						,@currDDMBatch AS MovementDDMBatch
						,'0' AS MovementIsPostedToItrack
						,'0' AS MovementIsPostedAfterCancellation
					FROM #tempSO
					) x --MovementStatusLog

				INSERT INTO MovementStatusLog (
					MovementStatusLogId
					,MovementStatusLog_MovementId
					,MovementStatusLogStatus
					,MovementStatusLogModUserId
					,MovementStatusLogModDate
					,MovementStatusLogDDMSiteId
					,MovementStatusLogDDMBatch
					)
				SELECT newid() AS MovementStatusLogId
					,x.*
				FROM (
					SELECT DISTINCT movement.MovementID AS MovementStatusLog_MovementId
						,STATE AS MovementStatusLogStatus
						,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementStatusLogModUserId
						,getdate() AS MovementStatusLogModDate
						,@currDDMSite AS MovementStatusLogDDMSiteId
						,@currDDMBatch AS MovementStatusLogDDMBatch
					FROM (
						SELECT 'O' STATE
							,getdate() ModDate
						
						UNION
						
						SELECT 'C'
							,dateadd(s, 1, getdate()) ModDate
						
						UNION
						
						SELECT 'E'
							,dateadd(s, 2, getdate()) ModDate
						) StatusLog
					CROSS JOIN movement WITH (NOLOCK)
					INNER JOIN #tempSO ON #tempSO.batchid = movement.Movement_SalesOrderID
					) x

				BEGIN --[Update Stock location qty]
					--create new StorageLocation if not existed
					INSERT INTO LocationProductQuantity (
						LocationProductQuantityId
						,LocationProductQuantity_LocationId
						,LocationProductQuantityOK_ProductConversionRuleId
						,LocationProductQuantityOKStock
						,LocationProductQuantityDamaged_ProductConversionRuleId
						,LocationProductQuantityDamagedStock
						,LocationProductQuantityExpired_ProductConversionRuleId
						,LocationProductQuantityExpiredStock
						,LocationProductQuantityModUserId
						,LocationProductQuantityModDate
						,LocationProductQuantityDDMSiteId
						,LocationProductQuantityDDMBatch
						)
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
						,@currDDMSite AS LocationProductQuantityDDMSiteId
						,@currDDMBatch AS LocationProductQuantityDDMBatch
					FROM MovementProduct
					INNER JOIN ProductConversionRule ON MovementProduct.MovementProduct_ProductConversionRuleId = ProductConversionRule.ProductConversionRuleId
					INNER JOIN Location
					INNER JOIN MovementEndPoint ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
					INNER JOIN MovementProductList ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId ON MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId LEFT JOIN LocationProductQuantity ON Location.LocationId = LocationProductQuantity.LocationProductQuantity_LocationId
						AND ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityOK_ProductConversionRuleId WHERE (MovementEndPoint.MovementEndPointId IN (@MovementToEndPointIdO))
						AND (LocationProductQuantity.LocationProductQuantityId IS NULL)

					UPDATE LocationProductQuantity
					SET LocationProductQuantityOKStock = LocationProductQuantityOKStock - MovementProductQuantity
					FROM ProductConversionRule
					INNER JOIN LocationProductQuantity ON ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityOK_ProductConversionRuleId
					INNER JOIN Location ON LocationProductQuantity.LocationProductQuantity_LocationId = Location.LocationId
					INNER JOIN MovementEndPoint ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
					INNER JOIN MovementProduct ON ProductConversionRule.ProductConversionRuleId = MovementProduct.MovementProduct_ProductConversionRuleId
					INNER JOIN MovementProductList ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId
						AND MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId
					WHERE (MovementEndPoint.MovementEndPointId = @MovementToEndPointIdO)
				END --[Update Stock location qty]
				
		END --[Generate Movement]

		BEGIN --[assign to journey]

			UPDATE salesorder
			SET SalesOrder_VisitId = Visit.VisitId
				,SalesOrder_SalesTypeId = CASE 
					WHEN convert(DATE, salesorder.SalesOrderOrderDate) < convert(DATE, salesorder.SalesOrderDeliveryDate)
						THEN '41141699-83DB-42F9-978B-CBEB3E8136E6'
					ELSE '6F21B6CD-8DE9-4154-B17B-01F872801761'
					END
			FROM dbo.Visit
			INNER JOIN dbo.Journey ON dbo.Visit.Visit_JourneyId = dbo.Journey.JourneyId
				AND journeystatus IN (
					'O'
					,'S'
					)
			INNER JOIN SalesOrder ON salesOrder.SalesOrder_CustomerId = Visit.Visit_CustomerId
				AND convert(DATE, SalesOrderOrderDate) = convert(DATE, Journey.JourneyPlannedStartDateTime)
			WHERE salesorderid = @batchid
				AND visitstatus NOT IN ('C') 
				and SalesOrderReferenceNumber NOT IN ('01','02')

			IF @@rowcount > 0
			BEGIN
				UPDATE invoice
				SET Invoice_SalesTypeId = SalesOrder_SalesTypeId
				FROM Invoice
				INNER JOIN SalesOrder ON Invoice.Invoice_SalesOrderId = SalesOrder.SalesOrderId
				WHERE salesorder.salesorderid = @batchid

				INSERT INTO VisitActivity (
					VisitActivityId
					,VisitActivity_ActivityId
					,VisitActivity_VisitId
					,VisitActivity_SalesCycleActivityId
					,VisitActivityInfotext
					,VisitActivityEntityId
					,VisitActivity_CancellationReasonId
					,VisitActivityStatus
					,VisitActivityModUserId
					,VisitActivityModDate
					,VisitActivityDDMSiteId
					,VisitActivityDDMBatch
					,VisitActivityApprovalStatus
					,VisitActivityActivityDuration
					)
				SELECT newid() AS VisitActivityId
					,CASE 
						WHEN convert(DATE, salesorder.SalesOrderOrderDate) < convert(DATE, salesorder.SalesOrderDeliveryDate)
							THEN '6706F26A-F048-4F3F-BCE7-BC8F17B2633D'
						ELSE '495F9BB4-D685-45B0-BAD6-109D722B08DC'
						END AS VisitActivity_ActivityId
					,SalesOrder_VisitId AS VisitActivity_VisitId
					,NULL AS VisitActivity_SalesCycleActivityId
					,NULL AS VisitActivityInfotext
					,SalesOrder.SalesOrderId AS VisitActivityEntityId
					,NULL AS VisitActivity_CancellationReasonId
					,'E' AS VisitActivityStatus
					,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS VisitActivityModUserId
					,getdate() AS VisitActivityModDate
					,@currDDMSite AS VisitActivityDDMSiteId
					,@currDDMBatch AS VisitActivityDDMBatch
					,'N' AS VisitActivityApprovalStatus
					,10 AS VisitActivityActivityDuration
				FROM SalesOrder
				WHERE SalesOrder.SalesOrderId = @batchid
			END
		END --[assign to journey]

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
			,'[AYOtoISMS_Order_LoadSO]'
			,'I'
			,'SO Creation process completed'
			,getdate()
			)

		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		IF ERROR_NUMBER() = 1205
		BEGIN
			WAITFOR DELAY '00:00:01'
			GOTO RETRY
		END

		SET @result = 'Execution error on AYOtoISMS_Order_LoadSO line ' + CAST(ERROR_LINE() AS VARCHAR(50)) + ' :  ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()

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
			,'[AYOtoISMS_Order_LoadSO]'
			,'E'
			,@result
			,getdate()
			)

	END CATCH 

	FETCH NEXT FROM curbatchid INTO @batchid
END

CLOSE curbatchid
DEALLOCATE curbatchid

