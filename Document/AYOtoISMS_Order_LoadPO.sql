
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

--use SMSIndonesia_BES_PRD_UAT
--DECLARE @batchid uniqueidentifier = '$(BatchId)'
declare @areacode nvarchar(10) = '$(AreaCode)'
DECLARE @lineid uniqueidentifier -- = '0F1B9B19-A7CE-4EF8-A78C-49738D56057B'
DECLARE @result nvarchar(500)

IF NOT EXISTS(
SELECT 'a'
      FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundCreditNote
      WHERE RIGHT(RTRIM(areacode), 3) = (SELECT RIGHT(RTRIM(SiteInfoDDMSiteDescription), 3) FROM siteinfo)
      AND areacode = @areacode      
      AND ayostatus = 'created' 
	  and Status = 'V' and convert(date,createddate) >= convert(date,getdate()-7)
	) GOTO EndSkip

RETRY:
  BEGIN TRANSACTION
    BEGIN TRY

      SELECT DISTINCT * INTO #tempPO
      FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundCreditNote
      WHERE RIGHT(RTRIM(areacode), 3) = (SELECT RIGHT(RTRIM(SiteInfoDDMSiteDescription), 3) FROM siteinfo)
      AND areacode = @areacode      
      AND ayostatus = 'created' 
	  and Status = 'V' and convert(date,createddate) >= convert(date,getdate()-7)

      CREATE TABLE #tempCreditNoteCode (
        CodeNumberCounterId uniqueidentifier,
        CodeNumberCounterCode nvarchar(64),
        CodeNumberCounterCounter bigint,
        CodeNumberCounterDigitCount int,
        CodeNumberCounterModUserId uniqueidentifier,
        CodeNumberCounterModDate datetime
      )
      DECLARE @OrigValueWithPadding nvarchar(12)
      DECLARE @DDMSiteAutoCodePrefix nvarchar(12)
      DECLARE @OrigValue int
      DECLARE @Length int
      DECLARE @currDDMSite uniqueidentifier = (SELECT
        SiteInfo_DDMSiteId
      FROM SiteInfo)
      DECLARE @currDDMBatch int = (SELECT
        SiteInfoDDMBatch
      FROM SiteInfo)
      BEGIN --[Generate PurchaseOrder]
        INSERT INTO #tempCreditNoteCode EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'PURCHASEORDER',
                                                                            @CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
        SET
        @OrigValueWithPadding = ''
        SELECT
          @OrigValue = CodeNumberCounterCounter,
          @Length = CodeNumberCounterDigitCount
        FROM #tempCreditNoteCode
        IF (
          LEN(@OrigValue) >= @Length
          )
        BEGIN
          SET
          @OrigValueWithPadding = CAST(
          (@OrigValue) AS varchar
          )
        END
        ELSE
        BEGIN
          SET
          @OrigValueWithPadding = REPLICATE(
          '0',
          @Length - LEN(@OrigValue)
          ) + CAST(
          (@OrigValue) AS varchar
          )
        END
        SELECT
          @DDMSiteAutoCodePrefix = DDMSiteAutoCodePrefix
        FROM SiteInfo
        INNER JOIN DDMSite
          ON SiteInfo_DDMSiteId = DDMSiteId


        INSERT INTO purchaseorder (PurchaseOrderId, PurchaseOrderCode,
        PurchaseOrderOrderDate, PurchaseOrderReferenceNumber,
        PurchaseOrderDeliveryType, PurchaseOrderDeliveryDate,
        PurchaseOrder_PurchaseTypeId, PurchaseOrderOrder_CustomerId,
        PurchaseOrderDelivery_CustomerId,
        PurchaseOredrBilling_CustomerId,
        PurchaseOrderPaying_CustomerId,
        PurchaseOrder_BusinessOperationSiteId,
        PurchaseOrder_MovementTypeId, PurchaseOrder_CancellationReasonId,
        PurchaseOrder_ReasonId, PurchaseOrderDiscountFor,
        PurchaseOrderPriceListFor, PurchaseOrderDocumentCurrencyForm,
        PurchaseOrderLicenseForm, PurchaseOrderBlockCustomerFrom,
        PurchaseOrderCreditLimitFrom, PurchaseOrderAllPriceCategory,
        PurchaseOrderOriginal_CurrencyId,
        PurchaseOrderDocument_CurrencyId,
        PurchaseOrderBase_CurrencyId, PurchaseOrderSndBase_CurrencyId,
        PurchaseOrder_PriceListId, PurchaseOrderNetAmountDocCur,
        PurchaseOrderNetAmountBasCur, PurchaseOrderNetAmountSbsCur,
        PurchaseOrder_ContactId, PurchaseOrder_VisitId,
        PurchaseOrderStatus, PurchaseOrderModUserId,
        PurchaseOrderModDate, PurchaseOrderDDMSiteId,
        PurchaseOrderDDMBatch, PurchaseOrderDSDRevision)
          SELECT
          DISTINCT
            lineid AS PurchaseOrderId,
            LTRIM(
            RTRIM(@DDMSiteAutoCodePrefix)
            ) + LTRIM(
            RTRIM(@OrigValueWithPadding)
            ) AS PurchaseOrderCode,
            created_at AS PurchaseOrderOrderDate,
            'AYO' AS PurchaseOrderReferenceNumber,
            'C' AS PurchaseOrderDeliveryType,
            productReturn_PickUpDate AS PurchaseOrderDeliveryDate,
            '48856890-7828-4F6A-9554-B1270324797D' AS PurchaseOrder_PurchaseTypeId,
            Customer.CustomerId AS PurchaseOrderOrder_CustomerId,
            Customer.CustomerId AS PurchaseOrderDelivery_CustomerId,
            Customer.CustomerId AS PurchaseOredrBilling_CustomerId,
            Customer.CustomerId AS PurchaseOrderPaying_CustomerId,
            Position.PositionSupplier_BusnOperationSiteId AS PurchaseOrder_BusinessOperationSiteId,
            NULL AS PurchaseOrder_MovementTypeId,
            NULL AS PurchaseOrder_CancellationReasonId,
            NULL AS PurchaseOrder_ReasonId,
            ' ' AS PurchaseOrderDiscountFor,
            'O' AS PurchaseOrderPriceListFor,
            'B' AS PurchaseOrderDocumentCurrencyForm,
            'P' AS PurchaseOrderLicenseForm,
            'P' AS PurchaseOrderBlockCustomerFrom,
            'P' AS PurchaseOrderCreditLimitFrom,
            0 AS PurchaseOrderAllPriceCategory,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS PurchaseOrderOriginal_CurrencyId,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS PurchaseOrderDocument_CurrencyId,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS PurchaseOrderBase_CurrencyId,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS PurchaseOrderSndBase_CurrencyId,
            PriceList.PriceListID AS PurchaseOrder_PriceListId,
            0 AS PurchaseOrderNetAmountDocCur,
            0 AS PurchaseOrderNetAmountBasCur,
            0 AS PurchaseOrderNetAmountSbsCur,
            Contact.contactID AS PurchaseOrder_ContactId,
            NULL AS PurchaseOrder_VisitId,
            'E' AS PurchaseOrderStatus,
            'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS PurchaseOrderModUserId,
            GETDATE() AS PurchaseOrderModDate,
            @currDDMSite AS PurchaseOrderDDMSiteId,
            @currDDMBatch AS PurchaseOrderDDMBatch,
            0 asPurchaseOrderDSDRevision
          FROM Position
          INNER JOIN PositionGeoTreeArea
            ON Position.PositionId = PositionGeoTreeArea.PositionGeoTreeArea_PositionId
            INNER JOIN [#tempPO]
            INNER JOIN Customer
              ON Customer.CustomerCode = [#tempPO].[ISMS Code]
            INNER JOIN CustomerGeoTreeArea
              ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
              ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
            CROSS APPLY (SELECT
            TOP 1
              Customer.CustomerID,
              PriceList.PriceListId
            FROM PriceList
            INNER JOIN PriceCategoryPriceList
              ON PriceList.PriceListId = PriceCategoryPriceList.PriceCategoryPriceList_PriceListId
              INNER JOIN Customer
                ON PriceCategoryPriceList.PriceCategoryPriceList_PriceCategoryTypeId = Customer.CustomerPurchase_PriceCategoryTypeId
            WHERE (
            Customer.CustomerCode = [#tempPO].[ISMS Code])
            AND priceliststatus = 'F'
            AND CONVERT(date, pricelistDate) <= CONVERT(date, [#tempPO].productReturn_PickUpDate)
            ORDER BY pricelistdate DESC) AS PriceList
            INNER JOIN Contact
              ON Customer.CustomerId = Contact.Contact_CustomerId
              AND ContactCode = '1'
        --Group by 
        --  #tempPO.lineid,#tempPO.created_at,#tempPO.ProductReturnID,#tempPO.ProductReturn_PickUpDate,Customer.CustomerId,PriceList.PriceListId,Contact.ContactId  ,Position.PositionSupplier_BusnOperationSiteId
        --GeneratePurchaseOrderStatusLog
        INSERT INTO purchaseorderstatuslog (PurchaseOrderStatusLogId, PurchaseOrderStatusLogStatus,
        PurchaseOrderStatusLog_PurchaseOrderId,
        PurchaseOrderStatusLogModUserId,
        PurchaseOrderStatusLogModDate,
        PurchaseOrderStatusLogDDMSiteId,
        PurchaseOrderStatusLogDDMBatch)
          SELECT
            NEWID() AS PurchaseOrderStatusLogId,
            *
          FROM (SELECT
          DISTINCT
            state AS PurchaseOrderStatusLogStatus,
            purchaseOrder.PurchaseOrderID AS PurchaseOrderStatusLog_PurchaseOrderId,
            'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS PurchaseOrderStatusLogModUserId,
            ModDate AS PurchaseOrderStatusLogModDate,
            purchaseOrder.PurchaseOrderDDMSiteId AS PurchaseOrderStatusLogDDMSiteId,
            purchaseOrder.PurchaseOrderDDMBatch AS PurchaseOrderStatusLogDDMBatch
          FROM [#tempPO]
          CROSS
          JOIN (SELECT
            'O' state,
            GETDATE() ModDate
          UNION
          SELECT
            'C',
            DATEADD(
            s,
            1,
            GETDATE()
            ) ModDate
          UNION
          SELECT
            'K',
            DATEADD(
            s,
            2,
            GETDATE()
            ) ModDate
          UNION
          SELECT
            'E',
            DATEADD(
            s,
            3,
            GETDATE()
            ) ModDate) status
            INNER JOIN purchaseOrder
              ON PurchaseOrder.PurchaseOrderid = [#tempPO].Lineid) x
      END --[Generate PurchaseOrder]
      BEGIN --[Generate PurchaseOrderProduct]

        DECLARE @PurchaseOrderProductId uniqueidentifier = NEWID()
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
          SELECT DISTINCT
            NEWID() AS PurchaseOrderProductId,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductGrossAmountOrgCur,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductGrossAmountDocCur,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductGrossAmountBasCur,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductGrossAmountSbsCur,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductNetAmountOrgCur,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductNetAmountDocCur,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductNetAmountBasCur,
            PricelistProduct.PricelistProductPrice * [#tempPO].Amount AS PurchaseOrderProductNetAmountSbsCur,
            amount AS PurchaseOrderProductQuantity,
            amount AS PurchaseOrderProductRemainingQuantity,
            NULL AS PurchaseOrderProduct_PurchaseOrderProductId,
            [#tempPO].LineID AS PurchaseOrderProduct_PurchaseOrderId,
            ProductConversionRule.ProductConversionRuleId AS PurchaseOrderProduct_ProductConversionRuleId,
            'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS PurchaseOrderProductModUserId,
            GETDATE() AS PurchaseOrderProductModDate,
            PurchaseOrder.PurchaseOrderDDMSiteId AS PurchaseOrderProductDDMSiteId,
            PurchaseOrder.PurchaseOrderDDMBatch AS PurchaseOrderProductDDMBatch
          FROM Product
          INNER JOIN ProductConversionRule
            ON Product.ProductId = ProductConversionRule.ProductConversionRule_ProductId
            INNER JOIN [#tempPO]
              ON Product.ProductSRCCode = [#tempPO].Product_return_code
            INNER JOIN PurchaseOrder
              ON PurchaseOrder.PurchaseOrderId = [#tempPO].Lineid
            INNER JOIN UnitOfMeasure
              ON ProductConversionRule.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId
              AND UnitOfMeasureCode = 'PACK'
            INNER JOIN PriceListProduct
              ON ProductConversionRule.ProductConversionRuleId = PriceListProduct.PriceListProduct_ProductConversionRuleId
              AND PriceListProduct.PriceListProduct_PriceListId = PurchaseOrder.PurchaseOrder_PriceListId

        UPDATE purchaseorder
        SET PurchaseOrderNetAmountDocCur = h.PurchaseOrderNetAmountDocCur,
            PurchaseOrderNetAmountBasCur = h.PurchaseOrderNetAmountDocCur,
            PurchaseOrderNetAmountSbsCur = h.PurchaseOrderNetAmountDocCur
        FROM (SELECT
          SUM(PurchaseOrderProductNetAmountDocCur) AS PurchaseOrderNetAmountDocCur
        FROM PurchaseOrderProduct WITH (NOLOCK)
        INNER JOIN purchaseorder WITH (NOLOCK)
          ON purchaseOrder.PurchaseOrderId = PurchaseOrderProduct_PurchaseOrderId
        WHERE purchaseorderId = (SELECT DISTINCT TOP 1
          lineid
        FROM [#temppo])) h
        WHERE purchaseorderId = (SELECT DISTINCT TOP 1
          lineid
        FROM [#temppo])

        UPDATE customer
        SET CustomerAvailableCreditNote = CustomerAvailableCreditNote - PurchaseOrderNetAmountDocCur
        FROM customer
        INNER JOIN purchaseOrder
          ON purchaseOrder.PurchaseOrderOrder_CustomerId = customer.customerid
        WHERE purchaseOrder.purchaseorderId = (SELECT DISTINCT TOP 1
          lineid
        FROM [#temppo])


      END --[Generate PurchaseOrderProduct]
      BEGIN --[Generate CreditNote]
        TRUNCATE TABLE #tempCreditNoteCode
        INSERT INTO #tempCreditNoteCode EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'CREDITNOTE',
                                                                            @CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
        SET
        @OrigValueWithPadding = ''
        SELECT
          @OrigValue = CodeNumberCounterCounter,
          @Length = CodeNumberCounterDigitCount
        FROM #tempCreditNoteCode
        IF (
          LEN(@OrigValue) >= @Length
          )
        BEGIN
          SET
          @OrigValueWithPadding = CAST(
          (@OrigValue) AS varchar
          )
        END
        ELSE
        BEGIN
          SET
          @OrigValueWithPadding = REPLICATE(
          '0',
          @Length - LEN(@OrigValue)
          ) + CAST(
          (@OrigValue) AS varchar
          )
        END
        INSERT INTO CreditNote (CreditNoteId, CreditNoteCode, CreditNoteIssueDate,
        CreditNoteLegalNumber, CreditNote_PurchaseOrderId,
        CreditNote_BusnOperationSiteId,
        CreditNoteDocumentCurrency_CurrencyId,
        CreditNoteNetAmountDocCur, CreditNoteOutStandingAmountDocCur,
        CreditNoteBaseCurrency_CurrencyId,
        CreditNoteNetAmountBasCur, CreditNoteOriginal_CurrencyId,
        CreditNoteSecondaryBase_CurrencyId,
        CreditNoteNetAmountSbsCur, CreditNote_PurchaseTypeId,
        CreditNoteBilling_CustomerId, CreditNotePaying_CustomerId,
        CreditNote_PriceListId, CreditNotePosted,
        CreditNotePrinted, CreditNote_CancellationReasonId,
        CreditNotePurchaseOrderCopy, CreditNoteAutoNumber,
        CreditNoteSkipLegalNumber, CreditNotePrefixCounter,
        CreditNotePositionSpecificCounter,
        CreditNoteDueDate, CreditNoteStatus,
        CreditNoteModUserId, CreditNoteModDate,
        CreditNoteDDMSiteId, CreditNoteDDMBatch,
        CreditNoteCustomerInvoiceNumber,
        CreditNoteCustomerInvoiceTaxNumber,
        CreditNoteCustomerNotaReturnNumber,
        CreditNoteCustomerIsPKP, CreditNoteCustomerIsBuyBack,
        CreditNoteCustomerNotaReturnTaxNumber)
          SELECT
            NEWID() AS CreditnoteID,
            *
          FROM (SELECT
          DISTINCT
            LTRIM(
            RTRIM(@DDMSiteAutoCodePrefix)
            ) + LTRIM(
            RTRIM(@OrigValueWithPadding)
            ) AS CreditNoteCode,
            ProductReturn_PickUpDate AS CreditNoteIssueDate,
            'AYOCN' + ISNULL(RTRIM(Position.PositionCode), '') AS CreditnoteLegalNumber,
            lineid AS CreditNote_PurchaseOrderId,
            PurchaseOrder.PurchaseOrder_BusinessOperationSiteId AS CreditNote_BusnOperationSiteId,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS CreditNoteDocumentCurrency_CurrencyId,
            PurchaseOrder.PurchaseOrderNetAmountDocCur AS CreditNoteNetAmountDocCur,
            PurchaseOrder.PurchaseOrderNetAmountDocCur AS CreditNoteOutStandingAmountDocCur,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS CreditNoteBaseCurrency_CurrencyId,
            PurchaseOrder.PurchaseOrderNetAmountDocCur AS CreditNoteNetAmountBasCur,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS CreditNoteOriginal_CurrencyId,
            '512D0796-EBB6-47A9-9C21-B58DD22E7041' AS CreditNoteSecondaryBase_CurrencyId,
            PurchaseOrder.PurchaseOrderNetAmountDocCur AS CreditNoteNetAmountSbsCur,
            '48856890-7828-4F6A-9554-B1270324797D' AS CreditNote_PurchaseTypeId,
            PurchaseOrder.PurchaseOrderOrder_CustomerId AS CreditNoteBilling_CustomerId,
            PurchaseOrder.PurchaseOrderOrder_CustomerId AS CreditNotePaying_CustomerId,
            PurchaseOrder.PurchaseOrder_PriceListId AS CreditNote_PriceListId,
            '0' AS CreditNotePosted,
            '0' AS CreditNotePrinted,
            NULL AS CreditNote_CancellationReasonId,
            '1' AS CreditNotePurchaseOrderCopy,
            '1' AS CreditNoteAutoNumber,
            '0' AS CreditNoteSkipLegalNumber,
            '' AS CreditNotePrefixCounter,
            '1' AS CreditNotePositionSpecificCounter,
            NULL AS CreditNoteDueDate,
            'I' AS CreditNoteStatus,
            'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS CreditNoteModUserID,
            GETDATE() AS CreditNoteModDate,
            PurchaseOrder.PurchaseOrderDDMSiteId AS CreditNoteDDMSiteID,
            PurchaseOrder.PurchaseOrderDDMBatch AS CreeditnoteDDMBatch,
            '' AS CreditNoteCustomerInvoiceNumber,
            '' AS CreditNoteCustomerInvoiceTaxNumber,
            '' AS CreditNoteCustomerNotaReturnNumber,
            '0' AS CreditNoteCustomerIsPKP,
            '0' AS CreditNoteCustomerIsBuyBack,
            '' AS CreditNoteCustomerNotaReturnTaxNumber
          FROM PositionGeoTreeArea
          INNER JOIN Position
            ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId
            INNER JOIN [#tempPO]
            INNER JOIN PurchaseOrder
              ON PurchaseOrder.PurchaseOrderId = [#tempPO].lineid
            INNER JOIN Customer
              ON Customer.CustomerCode = [#tempPO].[ISMS Code]
            INNER JOIN CustomerGeoTreeArea
              ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
              ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId) x --exec ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode=N'CNSJOGSJOG088AU',@CodeNumberCounterModUserId='EA8DA450-4564-4359-9D08-DCDB3591AD16'

        UPDATE ISMSINTDB_ID.dbo.AYO2ISMSInboundCreditNote
        SET CreditNoteCode = LTRIM(
        RTRIM(@DDMSiteAutoCodePrefix)
        ) + LTRIM(
        RTRIM(@OrigValueWithPadding)
        )
        WHERE RIGHT(RTRIM(areacode), 3) = (SELECT
          RIGHT(RTRIM(SiteInfoDDMSiteDescription), 3)
        FROM siteinfo)
        AND lineid = @lineid



        UPDATE customer
        SET CustomerAvailableCreditNote = CustomerAvailableCreditNote - PurchaseOrder.PurchaseOrderNetAmountDocCur
        FROM customer
        INNER JOIN purchaseorder
          ON PurchaseOrderOrder_CustomerId = customer.customerid
          INNER JOIN [#tempPO]
            ON PurchaseOrder.PurchaseOrderId = [#tempPO].lineid


        TRUNCATE TABLE #tempCreditNoteCode
        DECLARE @CodeNumberCounterCode nvarchar(24) = (SELECT
        DISTINCT TOP 1
          creditnotelegalnumber
        FROM creditnote
        INNER JOIN [#tempPO]
          ON creditnote.CreditNote_PurchaseOrderId = [#tempPO].LineID)




        IF NOT EXISTS (SELECT
            'a'
          FROM codenumbercounter
          WHERE codenumbercountercode = @CodeNumberCounterCode)
        BEGIN
          --print @CodeNumberCounterCode
          EXEC [CreateCodeNumberCounter] @CodeNumberCounterCode = @CodeNumberCounterCode,
                                         @CodeNumberCounterCounter = 0,
                                         @CodeNumberCounterDigitCode = 7,
                                         @CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
        END



        INSERT INTO #tempCreditNoteCode EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = @CodeNumberCounterCode,
                                                                            @CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
        -- select * from #tempCreditNoteCode
        SET
        @OrigValueWithPadding = ''
        SELECT
          @OrigValue = CodeNumberCounterCounter,
          @Length = 6
        FROM #tempCreditNoteCode
        IF (
          LEN(@OrigValue) >= @Length
          )
        BEGIN
          SET
          @OrigValueWithPadding = CAST(
          (@OrigValue) AS varchar
          )
        END
        ELSE
        BEGIN
          SET
          @OrigValueWithPadding = REPLICATE(
          '0',
          @Length - LEN(@OrigValue)
          ) + CAST(
          (@OrigValue) AS varchar
          )
        END
        UPDATE creditnote
        SET creditnotelegalnumber = 'A' + RTRIM(position.positioncode) + '-' + LTRIM(
        RTRIM(@OrigValueWithPadding)
        )
        FROM creditnote
        INNER JOIN [#tempPO]
          ON creditnote.CreditNote_PurchaseOrderId = [#tempPO].LineID
          INNER JOIN Customer
            ON Customer.CustomerCode = [#tempPO].[ISMS Code]
          INNER JOIN CustomerGeoTreeArea
            ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
          INNER JOIN PositionGeoTreeArea
          INNER JOIN Position
            ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId
            ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId --CreditnoteStatusLog o then i


        INSERT INTO CreditnoteStatusLog (CreditNoteStatusLogId, CreditNoteStatusLogStatus,
        CreditNoteStatusLog_CreditNoteId,
        CreditNoteStatusLogModUserId, CreditNoteStatusLogModDate,
        CreditNoteStatusLogDDMSiteId, CreditNoteStatusLogDDMBatch)
          SELECT
            NEWID() AS CreditnoteStatusLogId,
            *
          FROM (SELECT
          DISTINCT
            status.State AS CreditNoteStatusLogStatus,
            Creditnote.CreditnoteID AS CreditNoteStatusLog_CreditnoteID,
            'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS CreditnoteStatusLogModUserId,
            status.ModDate AS CreditNoteStatusLogModDate,
            Creditnote.CreditNoteDDMSiteId,
            creditnote.CreditNoteDDMBatch
          FROM [#tempPO]
          INNER JOIN creditnote
            ON [#tempPO].Lineid = creditnote.CreditNote_PurchaseOrderId
            CROSS
            JOIN (SELECT
              'O' state,
              GETDATE() ModDate
            UNION
            SELECT
              'I',
              DATEADD(
              s,
              1,
              GETDATE()
              ) ModDate) status) x





      END --[Generate CreditNote]
      BEGIN --[Generate Movement]
        DECLARE @MovementProductListId uniqueidentifier
        IF EXISTS (SELECT
            'x'
          FROM #tempPO
          WHERE ReturnType = 'O')
        BEGIN --[Type O]
          --Generate MovementProductList
          SET @MovementProductListId = NEWID()
          INSERT INTO MovementProductList (MovementProductListId, MovementProductListModUserId,
          MovementProductListModDate, MovementProductListDDMSiteId,
          MovementProductListDDMBatch)
            SELECT
              @MovementProductListId AS MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductListModUserId,
              GETDATE() AS MovementProductListModDate,
              @currDDMSite AS MovementProductListDDMSiteId,
              @currDDMBatch AS MovementProductListDDMBatch --CreateMovementProduct 
          INSERT INTO MovementProduct (MovementProductId, MovementProduct_ProductConversionRuleId,
          MovementProduct_MovementProductListId,
          MovementProductQuantity, MovementProductModUserId,
          MovementProductModDate, MovementProductDDMSiteId,
          MovementProductDDMBatch)
            SELECT
            DISTINCT
              NEWID() AS MovementProductId,
              ProductConversionRuleId AS MovementProduct_ProductConversionRuleId,
              @MovementProductListId AS MovementProduct_MovementProductListId,
              amount AS MovementProductQuantity,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductModUserId,
              GETDATE() AS MovementProductModDate,
              @currDDMSite AS MovementProductDDMSiteId,
              @currDDMBatch AS MovementProductDDMBatch
            FROM #tempPO
            INNER JOIN Product
              ON Product.ProductSRCCode = [#tempPO].Product_return_code
              INNER JOIN ProductConversionRule
                ON Product.ProductId = ProductConversionRule.ProductConversionRule_ProductId
              INNER JOIN PurchaseOrder
                ON PurchaseOrder.PurchaseOrderId = [#tempPO].Lineid
              INNER JOIN UnitOfMeasure
                ON ProductConversionRule.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId
                AND UnitOfMeasureCode = 'PACK'
            WHERE ReturnType = 'O' --CreateMovementEndPoint 
          --MovementEndPointFrom 
          DECLARE @MovementFromEndPointIdO uniqueidentifier = NEWID()
          INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus,
          MovementEndPointType, MovementEndPoint_BusnOperationSiteId,
          MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,
          MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,
          MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId,
          MovementEndPointModUserId, MovementEndPointModDate,
          MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
            SELECT
            DISTINCT
              @MovementFromEndPointIdO AS MovementEndPointId,
              'O' AS MovementEndPointStockStatus,
              'C' AS MovementEndPointType,
              NULL AS MovementEndPoint_BusnOperationSiteId,
              purchaseOrder.PurchaseOrderOrder_CustomerId AS MovementEndPoint_CustomerId,
              NULL AS MovementEndPoint_EmployeeId,
              NULL AS MovementEndPoint_LocationId,
              NULL AS MovementEndPoint_JobFunctionId,
              NULL AS MovementEndPoint_PositionId,
              @MovementProductListId AS MovementEndPoint_MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,
              GETDATE() AS MovementEndPointModDate,
              @currDDMSite AS MovementEndPointDDMSiteId,
              @currDDMBatch AS MovementEndPointDDMBatch
            FROM #tempPO
            INNER JOIN purchaseOrder
              ON purchaseOrder.PurchaseOrderID = #tempPO.LineID
            WHERE ReturnType = 'O' --MovementEndPointTo 
          DECLARE @MovementToEndPointIdO uniqueidentifier = NEWID()
          INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus,
          MovementEndPointType, MovementEndPoint_BusnOperationSiteId,
          MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,
          MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,
          MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId,
          MovementEndPointModUserId, MovementEndPointModDate,
          MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
            SELECT
            DISTINCT
              @MovementToEndPointIdO AS MovementEndPointId,
              'O' AS MovementEndPointStockStatus,
              'P' AS MovementEndPointType,
              NULL AS MovementEndPoint_BusnOperationSiteId,
              NULL AS MovementEndPoint_CustomerId,
              NULL AS MovementEndPoint_EmployeeId,
              Location.LocationID AS MovementEndPoint_LocationId,
              NULL AS MovementEndPoint_JobFunctionId,
              LocationPosition.LocationPosition_PositionId AS MovementEndPoint_PositionId,
              @MovementProductListId AS MovementEndPoint_MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,
              GETDATE() AS MovementEndPointModDate,
              @currDDMSite AS MovementEndPointDDMSiteId,
              @currDDMBatch AS MovementEndPointDDMBatch
            FROM #tempPO
            INNER JOIN purchaseOrder
              ON purchaseOrder.PurchaseOrderID = #tempPO.LineID
              INNER JOIN CustomerGeoTreeArea
                ON CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId = PurchaseOrder.PurchaseOrderOrder_CustomerId
              INNER JOIN PositionGeoTreeArea
                ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
              INNER JOIN LocationPosition
                ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = LocationPosition.LocationPosition_PositionId
              INNER JOIN Location
                ON Location.LocationId = LocationPosition.LocationPosition_LocationId
              INNER JOIN LocationType
                ON Location.Location_LocationTypeId = LocationType.LocationTypeId
            WHERE ReturnType = 'O'
            AND LocationTypeCode = 'VAN    '
          TRUNCATE TABLE #tempCreditNoteCode
          INSERT INTO #tempCreditNoteCode EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'MOVEMENT',
                                                                              @CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
          SET
          @OrigValueWithPadding = ''
          SELECT
            @OrigValue = CodeNumberCounterCounter,
            @Length = CodeNumberCounterDigitCount
          FROM #tempCreditNoteCode
          IF (
            LEN(@OrigValue) >= @Length
            )
          BEGIN
            SET
            @OrigValueWithPadding = CAST(
            (@OrigValue) AS varchar
            )
          END
          ELSE
          BEGIN
            SET
            @OrigValueWithPadding = REPLICATE(
            '0',
            @Length - LEN(@OrigValue)
            ) + CAST(
            (@OrigValue) AS varchar
            )
          END
          INSERT INTO movement (MovementId, MovementCode, MovementDescription,
          MovementDate, MovementReason, MovementStatus,
          Movement_CancellationReasonId,
          MovementLegalNumber, Movement_MovementTypeId,
          MovementFrom_MovementEndPointId,
          MovementTo_MovementEndPointId,
          MovementRedirect_MovementEndPointId,
          Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
          MovementTransportCompanyDriverName,
          MovementTransportCompanyLicenceNumber,
          MovementTransportCompanyContractNumber,
          MovementFrom_JourneyId, MovementTo_JourneyId,
          Movement_SalesOrderId, Movement_PurchaseOrderId,
          Movement_ReconciliationId, MovementParent_MovementId,
          MovementPosted, MovementPrinted,
          MovementModUserId, MovementModDate,
          MovementDDMSiteId, MovementDDMBatch,
          MovementIsPostedToItrack, MovementIsPostedAfterCancellation)
            SELECT
              NEWID() AS MovementId,
              x.*
            FROM (SELECT
            DISTINCT
              LTRIM(
              RTRIM(@DDMSiteAutoCodePrefix)
              ) + LTRIM(
              RTRIM(@OrigValueWithPadding)
              ) AS MovementCode,
              'Movement for HH Return OK Goods' AS MovementDescription,
              ProductReturn_PickUpDate AS MovementDate,
              NULL AS MovementReason,
              'E' AS MovementStatus,
              NULL AS Movement_CancellationReasonId,
              NULL AS MovementLegalNumber,
              'C2CFC2A6-23D6-41D0-BFF1-95589B004FA0' AS Movement_MovementTypeId,
              @MovementFromEndPointIdO MovementFrom_MovementEndPointId,
              @MovementToEndPointIdO MovementTo_MovementEndPointId,
              NULL AS MovementRedirect_MovementEndPointId,
              NULL AS Movement_TransportCompanyId,
              NULL AS MovementTransportCompanyVehiclePlateNumber,
              NULL AS MovementTransportCompanyDriverName,
              NULL AS MovementTransportCompanyLicenceNumber,
              NULL AS MovementTransportCompanyContractNumber,
              NULL AS MovementFrom_JourneyId,
              NULL AS MovementTo_JourneyId,
              NULL AS Movement_SalesOrderId,
              #tempPO.Lineid AS Movement_PurchaseOrderId,
              NULL AS ovement_ReconciliationId,
              NULL AS MovementParent_MovementId,
              '0' AS MovementPosted,
              '0' AS MovementPrinted,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementModUserId,
              GETDATE() AS MovementModDate,
              @currDDMSite AS MovementDDMSiteId,
              @currDDMBatch AS MovementDDMBatch,
              '0' AS MovementIsPostedToItrack,
              '0' AS MovementIsPostedAfterCancellation
            FROM #tempPO
            WHERE ReturnType = 'O') x
        END --[Type O]

        IF EXISTS (SELECT
            'x'
          FROM #tempPO
          WHERE ReturnType = 'D')
        BEGIN --[Type D]
          --select * from #tempPO where ReturnType = 'D'
          --Generate MovementProductList
          SET @MovementProductListId = NEWID()
          INSERT INTO MovementProductList (MovementProductListId, MovementProductListModUserId,
          MovementProductListModDate, MovementProductListDDMSiteId,
          MovementProductListDDMBatch)
            SELECT
              @MovementProductListId AS MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductListModUserId,
              GETDATE() AS MovementProductListModDate,
              @currDDMSite AS MovementModDateMovementProductListDDMSiteId,
              @currDDMBatch AS MovementProductListDDMBatch --CreateMovementProduct 

          INSERT INTO MovementProduct (MovementProductId, MovementProduct_ProductConversionRuleId,
          MovementProduct_MovementProductListId,
          MovementProductQuantity, MovementProductModUserId,
          MovementProductModDate, MovementProductDDMSiteId,
          MovementProductDDMBatch)
            SELECT
            DISTINCT
              NEWID() AS MovementProductId,
              ProductConversionRuleId AS MovementProduct_ProductConversionRuleId,
              @MovementProductListId AS MovementProduct_MovementProductListId,
              amount AS MovementProductQuantity,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductModUserId,
              GETDATE() AS MovementProductModDate,
              @currDDMSite AS MovementProductDDMSiteId,
              @currDDMBatch AS MovementProductDDMBatch
            FROM #tempPO
            INNER JOIN Product
              ON Product.ProductSRCCode = [#tempPO].Product_return_code
              INNER JOIN ProductConversionRule
                ON Product.ProductId = ProductConversionRule.ProductConversionRule_ProductId
              INNER JOIN PurchaseOrder
                ON PurchaseOrder.PurchaseOrderId = [#tempPO].Lineid
              INNER JOIN UnitOfMeasure
                ON ProductConversionRule.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId
                AND UnitOfMeasureCode = 'PACK'
            WHERE ReturnType = 'D' --MovementEndPointFrom 
          DECLARE @MovementFromEndPointIdD uniqueidentifier = NEWID()
          INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus,
          MovementEndPointType, MovementEndPoint_BusnOperationSiteId,
          MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,
          MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,
          MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId,
          MovementEndPointModUserId, MovementEndPointModDate,
          MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
            SELECT
            DISTINCT
              @MovementFromEndPointIdD AS MovementEndPointId,
              'D' AS MovementEndPointStockStatus,
              'C' AS MovementEndPointType,
              NULL AS MovementEndPoint_BusnOperationSiteId,
              purchaseOrder.PurchaseOrderOrder_CustomerId AS MovementEndPoint_CustomerId,
              NULL AS MovementEndPoint_EmployeeId,
              NULL AS MovementEndPoint_LocationId,
              NULL AS MovementEndPoint_JobFunctionId,
              NULL AS MovementEndPoint_PositionId,
              @MovementProductListId AS MovementEndPoint_MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,
              GETDATE() AS MovementEndPointModDate,
              @currDDMSite AS MovementEndPointDDMSiteId,
              @currDDMBatch AS MovementEndPointDDMBatch
            FROM #tempPO
            INNER JOIN purchaseOrder
              ON purchaseOrder.PurchaseOrderID = #tempPO.LineID
            WHERE ReturnType = 'D' --MovementEndPointTo 
          DECLARE @MovementToEndPointIdD uniqueidentifier = NEWID()
          INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus,
          MovementEndPointType, MovementEndPoint_BusnOperationSiteId,
          MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,
          MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,
          MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId,
          MovementEndPointModUserId, MovementEndPointModDate,
          MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
            SELECT
            DISTINCT
              @MovementToEndPointIdD AS MovementEndPointId,
              'D' AS MovementEndPointStockStatus,
              'P' AS MovementEndPointType,
              NULL AS MovementEndPoint_BusnOperationSiteId,
              NULL AS MovementEndPoint_CustomerId,
              NULL AS MovementEndPoint_EmployeeId,
              Location.LocationID AS MovementEndPoint_LocationId,
              NULL AS MovementEndPoint_JobFunctionId,
              LocationPosition.LocationPosition_PositionId AS MovementEndPoint_PositionId,
              @MovementProductListId AS MovementEndPoint_MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,
              GETDATE() AS MovementEndPointModDate,
              @currDDMSite AS MovementEndPointDDMSiteId,
              @currDDMBatch AS MovementEndPointDDMBatch
            FROM #tempPO
            INNER JOIN purchaseOrder
              ON purchaseOrder.PurchaseOrderID = #tempPO.LineID
              INNER JOIN CustomerGeoTreeArea
                ON CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId = PurchaseOrder.PurchaseOrderOrder_CustomerId
              INNER JOIN PositionGeoTreeArea
                ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
              INNER JOIN LocationPosition
                ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = LocationPosition.LocationPosition_PositionId
              INNER JOIN Location
                ON Location.LocationId = LocationPosition.LocationPosition_LocationId
              INNER JOIN LocationType
                ON Location.Location_LocationTypeId = LocationType.LocationTypeId
            WHERE ReturnType = 'D'
            AND LocationTypeCode = 'VAN    '
          TRUNCATE TABLE #tempCreditNoteCode
          INSERT INTO #tempCreditNoteCode EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'MOVEMENT',
                                                                              @CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
          SET
          @OrigValueWithPadding = ''
          SELECT
            @OrigValue = CodeNumberCounterCounter,
            @Length = CodeNumberCounterDigitCount
          FROM #tempCreditNoteCode
          IF (
            LEN(@OrigValue) >= @Length
            )
          BEGIN
            SET
            @OrigValueWithPadding = CAST(
            (@OrigValue) AS varchar
            )
          END
          ELSE
          BEGIN
            SET
            @OrigValueWithPadding = REPLICATE(
            '0',
            @Length - LEN(@OrigValue)
            ) + CAST(
            (@OrigValue) AS varchar
            )
          END
          INSERT INTO movement (MovementId, MovementCode, MovementDescription,
          MovementDate, MovementReason, MovementStatus,
          Movement_CancellationReasonId,
          MovementLegalNumber, Movement_MovementTypeId,
          MovementFrom_MovementEndPointId,
          MovementTo_MovementEndPointId,
          MovementRedirect_MovementEndPointId,
          Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
          MovementTransportCompanyDriverName,
          MovementTransportCompanyLicenceNumber,
          MovementTransportCompanyContractNumber,
          MovementFrom_JourneyId, MovementTo_JourneyId,
          Movement_SalesOrderId, Movement_PurchaseOrderId,
          Movement_ReconciliationId, MovementParent_MovementId,
          MovementPosted, MovementPrinted,
          MovementModUserId, MovementModDate,
          MovementDDMSiteId, MovementDDMBatch,
          MovementIsPostedToItrack, MovementIsPostedAfterCancellation)
            SELECT
              NEWID() AS MovementId,
              x.*
            FROM (SELECT
            DISTINCT
              LTRIM(
              RTRIM(@DDMSiteAutoCodePrefix)
              ) + LTRIM(
              RTRIM(@OrigValueWithPadding)
              ) AS MovementCode,
              'Movement for HH Return DAMAG Goo' AS MovementDescription,
              ProductReturn_PickUpDate AS MovementDate,
              NULL AS MovementReason,
              'E' AS MovementStatus,
              NULL AS Movement_CancellationReasonId,
              NULL AS MovementLegalNumber,
              '59008C85-8AEA-46BD-9BD6-F51D53EECB60' AS Movement_MovementTypeId,
              @MovementFromEndPointIdD MovementFrom_MovementEndPointId,
              @MovementToEndPointIdD MovementTo_MovementEndPointId,
              NULL AS MovementRedirect_MovementEndPointId,
              NULL AS Movement_TransportCompanyId,
              NULL AS MovementTransportCompanyVehiclePlateNumber,
              NULL AS MovementTransportCompanyDriverName,
              NULL AS MovementTransportCompanyLicenceNumber,
              NULL AS MovementTransportCompanyContractNumber,
              NULL AS MovementFrom_JourneyId,
              NULL AS MovementTo_JourneyId,
              NULL AS Movement_SalesOrderId,
              #tempPO.Lineid AS Movement_PurchaseOrderId,
              NULL AS ovement_ReconciliationId,
              NULL AS MovementParent_MovementId,
              '0' AS MovementPosted,
              '0' AS MovementPrinted,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementModUserId,
              GETDATE() AS MovementModDate,
              @currDDMSite AS MovementDDMSiteId,
              @currDDMBatch AS MovementDDMBatch,
              '0' AS MovementIsPostedToItrack,
              '0' AS MovementIsPostedAfterCancellation
            FROM #tempPO
            WHERE ReturnType = 'D') x
        END --[Type D]

        IF EXISTS (SELECT
            'x'
          FROM #tempPO
          WHERE ReturnType = 'E')
        BEGIN --[Type E]
          --select * from #tempPO where ReturnType = 'E'
          --Generate MovementProductList
          SET
          @MovementProductListId = NEWID()
          INSERT INTO MovementProductList (MovementProductListId, MovementProductListModUserId,
          MovementProductListModDate, MovementProductListDDMSiteId,
          MovementProductListDDMBatch)
            SELECT
              @MovementProductListId AS MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductListModUserId,
              GETDATE() AS MovementProductListModDate,
              @currDDMSite AS MovementProductListDDMSiteId,
              @currDDMBatch AS MovementProductListDDMBatch --CreateMovementProduct 
          INSERT INTO MovementProduct (MovementProductId, MovementProduct_ProductConversionRuleId,
          MovementProduct_MovementProductListId,
          MovementProductQuantity, MovementProductModUserId,
          MovementProductModDate, MovementProductDDMSiteId,
          MovementProductDDMBatch)
            SELECT
            DISTINCT
              NEWID() AS MovementProductId,
              ProductConversionRuleId AS MovementProduct_ProductConversionRuleId,
              @MovementProductListId AS MovementProduct_MovementProductListId,
              amount AS MovementProductQuantity,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementProductModUserId,
              GETDATE() AS MovementProductModDate,
              @currDDMSite AS MovementProductDDMSiteId,
              @currDDMBatch AS MovementProductDDMBatch
            FROM #tempPO
            INNER JOIN Product
              ON Product.ProductSRCCode = [#tempPO].Product_return_code
              INNER JOIN ProductConversionRule
                ON Product.ProductId = ProductConversionRule.ProductConversionRule_ProductId
              INNER JOIN PurchaseOrder
                ON PurchaseOrder.PurchaseOrderId = [#tempPO].Lineid
              INNER JOIN UnitOfMeasure
                ON ProductConversionRule.ProductConversionRule_UnitOfMeasureId = UnitOfMeasure.UnitOfMeasureId
                AND UnitOfMeasureCode = 'PACK'
            WHERE ReturnType = 'E'
          DECLARE @MovementFromEndPointIdE uniqueidentifier = NEWID()
          INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus,
          MovementEndPointType, MovementEndPoint_BusnOperationSiteId,
          MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,
          MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,
          MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId,
          MovementEndPointModUserId, MovementEndPointModDate,
          MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
            SELECT
            DISTINCT
              @MovementFromEndPointIdE AS MovementEndPointId,
              'E' AS MovementEndPointStockStatus,
              'C' AS MovementEndPointType,
              NULL AS MovementEndPoint_BusnOperationSiteId,
              purchaseOrder.PurchaseOrderOrder_CustomerId AS MovementEndPoint_CustomerId,
              NULL AS MovementEndPoint_EmployeeId,
              NULL AS MovementEndPoint_LocationId,
              NULL AS MovementEndPoint_JobFunctionId,
              NULL AS MovementEndPoint_PositionId,
              @MovementProductListId AS MovementEndPoint_MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,
              GETDATE() AS MovementEndPointModDate,
              @currDDMSite AS MovementEndPointDDMSiteId,
              @currDDMBatch AS MovementEndPointDDMBatch
            FROM #tempPO
            INNER JOIN purchaseOrder
              ON purchaseOrder.PurchaseOrderID = #tempPO.LineID
            WHERE ReturnType = 'E' --MovementEndPointTo 
          DECLARE @MovementToEndPointIdE uniqueidentifier = NEWID()
          INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus,
          MovementEndPointType, MovementEndPoint_BusnOperationSiteId,
          MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,
          MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,
          MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId,
          MovementEndPointModUserId, MovementEndPointModDate,
          MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
            SELECT
            DISTINCT
              @MovementToEndPointIdE AS MovementEndPointId,
              'E' AS MovementEndPointStockStatus,
              'P' AS MovementEndPointType,
              NULL AS MovementEndPoint_BusnOperationSiteId,
              NULL AS MovementEndPoint_CustomerId,
              NULL AS MovementEndPoint_EmployeeId,
              Location.LocationID AS MovementEndPoint_LocationId,
              NULL AS MovementEndPoint_JobFunctionId,
              LocationPosition.LocationPosition_PositionId AS MovementEndPoint_PositionId,
              @MovementProductListId AS MovementEndPoint_MovementProductListId,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,
              GETDATE() AS MovementEndPointModDate,
              @currDDMSite AS MovementEndPointDDMSiteId,
              @currDDMBatch AS MovementEndPointDDMBatch
            FROM #tempPO
            INNER JOIN purchaseOrder
              ON purchaseOrder.PurchaseOrderID = #tempPO.LineID
              INNER JOIN CustomerGeoTreeArea
                ON CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId = PurchaseOrder.PurchaseOrderOrder_CustomerId
              INNER JOIN PositionGeoTreeArea
                ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
              INNER JOIN LocationPosition
                ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = LocationPosition.LocationPosition_PositionId
              INNER JOIN Location
                ON Location.LocationId = LocationPosition.LocationPosition_LocationId
              INNER JOIN LocationType
                ON Location.Location_LocationTypeId = LocationType.LocationTypeId
            WHERE ReturnType = 'E'
            AND LocationTypeCode = 'VAN    ' --CreateMovement
          TRUNCATE TABLE #tempCreditNoteCode
          INSERT INTO #tempCreditNoteCode EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'MOVEMENT',
                                                                              @CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
          SET
          @OrigValueWithPadding = ''
          SELECT
            @OrigValue = CodeNumberCounterCounter,
            @Length = CodeNumberCounterDigitCount
          FROM #tempCreditNoteCode
          IF (
            LEN(@OrigValue) >= @Length
            )
          BEGIN
            SET
            @OrigValueWithPadding = CAST(
            (@OrigValue) AS varchar
            )
          END
          ELSE
          BEGIN
            SET
            @OrigValueWithPadding = REPLICATE(
            '0',
            @Length - LEN(@OrigValue)
            ) + CAST(
            (@OrigValue) AS varchar
            )
          END
          INSERT INTO movement (MovementId, MovementCode, MovementDescription,
          MovementDate, MovementReason, MovementStatus,
          Movement_CancellationReasonId,
          MovementLegalNumber, Movement_MovementTypeId,
          MovementFrom_MovementEndPointId,
          MovementTo_MovementEndPointId,
          MovementRedirect_MovementEndPointId,
          Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
          MovementTransportCompanyDriverName,
          MovementTransportCompanyLicenceNumber,
          MovementTransportCompanyContractNumber,
          MovementFrom_JourneyId, MovementTo_JourneyId,
          Movement_SalesOrderId, Movement_PurchaseOrderId,
          Movement_ReconciliationId, MovementParent_MovementId,
          MovementPosted, MovementPrinted,
          MovementModUserId, MovementModDate,
          MovementDDMSiteId, MovementDDMBatch,
          MovementIsPostedToItrack, MovementIsPostedAfterCancellation)
            SELECT
              NEWID() AS MovementId,
              x.*
            FROM (SELECT
            DISTINCT
              LTRIM(
              RTRIM(@DDMSiteAutoCodePrefix)
              ) + LTRIM(
              RTRIM(@OrigValueWithPadding)
              ) AS MovementCode,
              'Movement for HH Return EXP Goods' AS MovementDescription,
              ProductReturn_PickUpDate AS MovementDate,
              NULL AS MovementReason,
              'E' AS MovementStatus,
              NULL AS Movement_CancellationReasonId,
              NULL AS MovementLegalNumber,
              '8483C3EC-60AD-422D-94EE-339FE91097B4' AS Movement_MovementTypeId,
              @MovementFromEndPointIdE MovementFrom_MovementEndPointId,
              @MovementToEndPointIdE MovementTo_MovementEndPointId,
              NULL AS MovementRedirect_MovementEndPointId,
              NULL AS Movement_TransportCompanyId,
              NULL AS MovementTransportCompanyVehiclePlateNumber,
              NULL AS MovementTransportCompanyDriverName,
              NULL AS MovementTransportCompanyLicenceNumber,
              NULL AS MovementTransportCompanyContractNumber,
              NULL AS MovementFrom_JourneyId,
              NULL AS MovementTo_JourneyId,
              NULL AS Movement_SalesOrderId,
              #tempPO.Lineid AS Movement_PurchaseOrderId,
              NULL AS ovement_ReconciliationId,
              NULL AS MovementParent_MovementId,
              '0' AS MovementPosted,
              '0' AS MovementPrinted,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementModUserId,
              GETDATE() AS MovementModDate,
              @currDDMSite AS MovementDDMSiteId,
              @currDDMBatch AS MovementDDMBatch,
              '0' AS MovementIsPostedToItrack,
              '0' AS MovementIsPostedAfterCancellation
            FROM #tempPO
            WHERE ReturnType = 'O') x



        END --[Type E]

        BEGIN --[Update Stock location qty]


          --create new StorageLocation if not existed
          INSERT INTO LocationProductQuantity (LocationProductQuantityId,
          LocationProductQuantity_LocationId,
          LocationProductQuantityOK_ProductConversionRuleId,
          LocationProductQuantityOKStock,
          LocationProductQuantityDamaged_ProductConversionRuleId,
          LocationProductQuantityDamagedStock,
          LocationProductQuantityExpired_ProductConversionRuleId,
          LocationProductQuantityExpiredStock,
          LocationProductQuantityModUserId,
          LocationProductQuantityModDate,
          LocationProductQuantityDDMSiteId,
          LocationProductQuantityDDMBatch)
            SELECT
              NEWID() AS LocationProductQuantityId,
              Location.LocationId AS LocationProductQuantity_LocationId,
              MovementProduct.MovementProduct_ProductConversionRuleId AS LocationProductQuantityOK_ProductConversionRuleId,
              '0' AS LocationProductQuantityOKStock,
              MovementProduct.MovementProduct_ProductConversionRuleId AS LocationProductQuantityDamaged_ProductConversionRuleId,
              0 AS LocationProductQuantityDamagedStock,
              MovementProduct.MovementProduct_ProductConversionRuleId AS LocationProductQuantityExpired_ProductConversionRuleId,
              0 AS LocationProductQuantityExpiredStock,
              'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS LocationProductQuantityModUserId,
              GETDATE() AS LocationProductQuantityModDate,
              @currDDMSite AS LocationProductQuantityDDMSiteId,
              @currDDMBatch AS LocationProductQuantityDDMBatch
            FROM MovementProduct
            INNER JOIN ProductConversionRule
              ON MovementProduct.MovementProduct_ProductConversionRuleId = ProductConversionRule.ProductConversionRuleId
              INNER JOIN Location
              INNER JOIN MovementEndPoint
                ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
              INNER JOIN MovementProductList
                ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId
                ON MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId
              LEFT OUTER JOIN LocationProductQuantity
                ON Location.LocationId = LocationProductQuantity.LocationProductQuantity_LocationId
                AND ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityOK_ProductConversionRuleId
            WHERE (MovementEndPoint.MovementEndPointId IN (@MovementToEndPointIdE, @MovementToEndPointIdO, @MovementToEndPointIdD))
            AND (LocationProductQuantity.LocationProductQuantityId IS NULL)

          UPDATE LocationProductQuantity
          SET LocationProductQuantityExpiredStock = LocationProductQuantityExpiredStock + MovementProductQuantity
          FROM ProductConversionRule
          INNER JOIN LocationProductQuantity
            ON ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityDamaged_ProductConversionRuleId
            INNER JOIN Location
              ON LocationProductQuantity.LocationProductQuantity_LocationId = Location.LocationId
            INNER JOIN MovementEndPoint
              ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
            INNER JOIN MovementProduct
              ON ProductConversionRule.ProductConversionRuleId = MovementProduct.MovementProduct_ProductConversionRuleId
            INNER JOIN MovementProductList
              ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId
              AND MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId
          WHERE (MovementEndPoint.MovementEndPointId = @MovementToEndPointIdE)


          UPDATE LocationProductQuantity
          SET LocationProductQuantityDamagedStock = LocationProductQuantityDamagedStock + MovementProductQuantity
          FROM ProductConversionRule
          INNER JOIN LocationProductQuantity
            ON ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityDamaged_ProductConversionRuleId
            INNER JOIN Location
              ON LocationProductQuantity.LocationProductQuantity_LocationId = Location.LocationId
            INNER JOIN MovementEndPoint
              ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
            INNER JOIN MovementProduct
              ON ProductConversionRule.ProductConversionRuleId = MovementProduct.MovementProduct_ProductConversionRuleId
            INNER JOIN MovementProductList
              ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId
              AND MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId
          WHERE (MovementEndPoint.MovementEndPointId = @MovementToEndPointIdD)

          UPDATE LocationProductQuantity
          SET LocationProductQuantityOKStock = LocationProductQuantityOKStock + MovementProductQuantity
          FROM ProductConversionRule
          INNER JOIN LocationProductQuantity
            ON ProductConversionRule.ProductConversionRuleId = LocationProductQuantity.LocationProductQuantityOK_ProductConversionRuleId
            INNER JOIN Location
              ON LocationProductQuantity.LocationProductQuantity_LocationId = Location.LocationId
            INNER JOIN MovementEndPoint
              ON Location.LocationId = MovementEndPoint.MovementEndPoint_LocationId
            INNER JOIN MovementProduct
              ON ProductConversionRule.ProductConversionRuleId = MovementProduct.MovementProduct_ProductConversionRuleId
            INNER JOIN MovementProductList
              ON MovementEndPoint.MovementEndPoint_MovementProductListId = MovementProductList.MovementProductListId
              AND MovementProduct.MovementProduct_MovementProductListId = MovementProductList.MovementProductListId
          WHERE (MovementEndPoint.MovementEndPointId = @MovementToEndPointIdO)

        END --[Update Stock location qty]

        --MovementStatusLog
        INSERT INTO MovementStatusLog (MovementStatusLogId, MovementStatusLog_MovementId,
        MovementStatusLogStatus, MovementStatusLogModUserId,
        MovementStatusLogModDate, MovementStatusLogDDMSiteId,
        MovementStatusLogDDMBatch)
          SELECT
            NEWID() AS MovementStatusLogId,
            x.*
          FROM (SELECT
          DISTINCT
            movement.MovementID AS MovementStatusLog_MovementId,
            state AS MovementStatusLogStatus,
            'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementStatusLogModUserId,
            ModDate AS MovementStatusLogModDate,
            @currDDMSite AS MovementStatusLogDDMSiteId,
            @currDDMBatch AS MovementStatusLogDDMBatch
          FROM movement WITH (NOLOCK)
          INNER JOIN #tempPO
            ON #tempPO.Lineid = movement.Movement_PurchaseOrderId
            CROSS JOIN (SELECT
              'O' state,
              GETDATE() ModDate
            UNION
            SELECT
              'C',
              DATEADD(
              s,
              1,
              GETDATE()
              ) ModDate
            UNION
            SELECT
              'E',
              DATEADD(
              s,
              2,
              GETDATE()
              ) ModDate) StatusLog) x --select * from #tempPO
      END --[Generate Movement]
      BEGIN --[assign to journey]

        INSERT INTO VisitActivity (VisitActivityId, VisitActivity_ActivityId, VisitActivity_VisitId, VisitActivity_SalesCycleActivityId, VisitActivityInfotext, VisitActivityEntityId, VisitActivity_CancellationReasonId, VisitActivityStatus, VisitActivityModUserId, VisitActivityModDate, VisitActivityDDMSiteId, VisitActivityDDMBatch, VisitActivityApprovalStatus, VisitActivityActivityDuration)
          SELECT
            NEWID() AS VisitActivityId,
            'A6C81745-CBAD-45A2-A760-F9E07C5BD3B5' AS VisitActivity_ActivityId,
            Visit.VisitId AS VisitActivity_VisitId,
            NULL AS VisitActivity_SalesCycleActivityId,
            NULL AS VisitActivityInfotext,
            PurchaseOrder.PurchaseOrderId AS VisitActivityEntityId,
            NULL AS VisitActivity_CancellationReasonId,
            'E' AS VisitActivityStatus,
            'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS VisitActivityModUserId,
            GETDATE() AS VisitActivityModDate,
            @currDDMSite AS VisitActivityDDMSiteId,
            @currDDMBatch AS VisitActivityDDMBatch,
            'N' AS VisitActivityApprovalStatus,
            10 AS VisitActivityActivityDuration
          FROM dbo.Visit
          INNER JOIN dbo.Journey
            ON dbo.Visit.Visit_JourneyId = dbo.Journey.JourneyId
            AND journeystatus IN ('O', 'S')
            INNER JOIN PurchaseOrder
              ON PurchaseOrder.PurchaseOrderOrder_CustomerId = Visit.Visit_CustomerId
              AND CONVERT(date, PurchaseOrderOrderDate) = CONVERT(date, Journey.JourneyPlannedStartDateTime)
          WHERE PurchaseOrder.PurchaseOrderId = @lineid
          AND visitstatus NOT IN ('C')

      END --[assign to journey]

    COMMIT TRANSACTION

  END TRY
  BEGIN CATCH
    ROLLBACK TRANSACTION
    IF ERROR_NUMBER() = 1205
    BEGIN
      WAITFOR DELAY '00:00:00.05'
      GOTO RETRY
    END

    SET @result = 'Execution error on SP_AYO2ISMS_LoadPO line ' + CAST(ERROR_LINE() AS varchar(50)) + ' : ' + CONVERT(nvarchar(15), ERROR_NUMBER()) + '-' + ERROR_MESSAGE()
    PRINT ('result=' + @result)
  END CATCH

EndSkip: