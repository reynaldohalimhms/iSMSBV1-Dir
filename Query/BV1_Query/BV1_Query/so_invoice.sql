;with SalesOrderInvoiceTmp as (
SELECT DISTINCT
   RIGHT(sor.customer_area, 3) AreaCode,
   sor.ayo_so_code AyoSOCode,
   i.ayo_invoice_code AyoInvoiceCode,
   ir.ayo_invoice_code AyoInvoiceCodeTrans,
   sor.sales_order_code SalesOrderCode,
   newid() InvoiceId,
   CASE 
		WHEN ISNULL(ir.ayo_invoice_code,'') <> '' THEN ir.ayo_invoice_code
		ELSE CONCAT(RTRIM(RIGHT(sor.customer_area,3)),FORMAT((rx.CodeNumberCounterCounter + 1) + (ROW_NUMBER() OVER(ORDER BY ir.updated_at) -1),'0000000')) 	
	END InvoiceCode,
	so.SalesOrderDeliveryDate AS InvoiceIssueDate,
	i.invoice_legal_number AS InvoiceLegalNumber,
	so.salesorderId AS Invoice_SalesOrderId,
	SalesOrder_BusnOperationSiteId AS Invoice_BusnOperationSiteId,
	'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceDocumentCurrency_CurrencyId,
	so.SalesOrderNetAmountDocCur AS InvoiceNetAmountDocCur,
	so.SalesOrderNetAmountDocCur AS InvoiceOutStandingAmountDocCur,
	'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceBaseCurrency_CurrencyId,
	so.SalesOrderNetAmountDocCur AS InvoiceNetAmountBasCur,
	'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceOriginal_CurrencyId,
	'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS InvoiceSecondaryBase_CurrencyId,
	so.SalesOrderNetAmountDocCur AS InvoiceNetAmountSbsCur,
	so.SalesOrder_SalesTypeId AS Invoice_SalesTypeId,
	so.SalesOrder_CustomerId AS InvoiceBilling_CustomerId,
	so.SalesOrder_CustomerId AS InvoicePaying_CustomerId,
	so.SalesOrder_PriceListId AS Invoice_PriceListId,
	0 AS InvoicePosted,
	1 AS InvoicePrinted,
	NULL AS Invoice_CancellationReasonId,
	1 AS InvoiceSalesOrderCopy,
	null AS InvoiceDueDate,
	1 AS InvoiceAutoNumber,
	0 AS InvoiceSkipLegalNumber,
	1 AS InvoicePrefixCounter,
	1 AS InvoicePositionSpecificCounter,
	1 AS InvoiceIsGroupInvoice,
	CASE 
		WHEN so.SalesOrderReferenceNumber IS NULL THEN 'O'
		ELSE 
			CASE WHEN ct.CustomerTypeCode IN ('LAMPHOP','GT') THEN 'I'
			ELSE 'C'
			END
		END AS InvoiceStatus
	,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS InvoiceModUserId,
	getdate() AS InvoiceModDate,
	so.SalesOrderDDMSiteId AS InvoiceDDMSiteId,
	so.SalesOrderDDMBatch AS InvoiceDDMBatch,
	1 AS InvoiceNumberOfPrints,
	'' AS InvoiceCustomerNameInTaxID,
	'' AS InvoiceCustomerAddressInTaxID,
	'' AS InvoiceCustomerEmailAddress,
	Customer.CustomerIsPKP AS InvoiceCustomerIsPKP,
	'' AS InvoiceTaxNumber,
	Customer.CustomerTaxNumber AS InvoiceCustomerTaxNumber
FROM SalesOrder so
INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult sor on sor.sales_order_code = so.SalesOrderCode
INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceProductRaw] soip on soip.ayo_so_code = sor.ayo_so_code
INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw]  i ON i.ayo_invoice_code = soip.ayo_invoice_code
LEFT JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceResult]  ir ON ir.ayo_invoice_code = i.ayo_invoice_code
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
	WITH (ROWLOCK)  where c.CodeNumberCounterCode='INVOICE'
) rx
where CustomerGeoTreeArea_GeoTreeId = 'EBCFD9D8-F9D0-4677-B101-FE1C43F4E78E' AND RIGHT(sor.customer_area,3) = 'SUB')
--select * from SalesOrderInvoiceTmp

--SELECT max(InvoiceCode) from SalesOrderInvoiceTmp WHERE ISNULL(SalesOrderInvoiceTmp.AyoInvoiceCodeTrans,'') = ''

--INSERT INTO ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceResult]([invoice_code], [sales_order_code], [sales_type], [invoice_legal_number], [customer_code], [invoice_issue_date], [price_list_code], [invoice_net_amount], [status], [cancellation_reason], [ayo_invoice_code], [updated_at], [csv_filename], [file_sequence])
--SELECT DISTINCT tmp.InvoiceCode invoice_code, tmp.SalesOrderCode sales_order_code, i.[sales_type], i.[invoice_legal_number], i.[customer_code], i.[invoice_issue_date], i.[price_list_code], i.[invoice_net_amount], i.[status], i.[cancellation_reason], i.[ayo_invoice_code], i.[updated_at], i.[csv_filename], i.[file_sequence]
--FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] i
--INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceProductRaw] iprod on i.ayo_invoice_code = iprod.ayo_invoice_code
--LEFT JOIN SalesOrderInvoiceTmp tmp on tmp.AyoInvoiceCode = i.ayo_invoice_code
--WHERE rtrim(tmp.AreaCode) = 'SUB' AND ISNULL(tmp.AyoInvoiceCodeTrans,'') = ''

 select * from SalesOrderInvoiceTmp;


 --92,000.0000
 --92,000.0000