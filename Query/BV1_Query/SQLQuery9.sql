select 
newid() CreditNoteProductId,
cnr.credit_note_id CreditNoteProduct_CreditNoteId,
'' CreditNoteProduct_ProductConversionRuleId,
'' CreditNoteProductGrossAmountOrgCur,
'' CreditNoteProductGrossAmountDocCur,
'' CreditNoteProductGrossAmountBasCur,
'' CreditNoteProductGrossAmountSbsCur,
'' CreditNoteProductNetAmountDocCur,
'' CreditNoteProductNetAmountBasCur,
'' CreditNoteProductNetAmountSbsCur,
'' CreditNoteProductQuantity,
'' CreditNoteProduct_CreditNoteProductId,
'' CreditNoteProductNetAmountOrgCur,
'' CreditNoteProductRemainingQuantity,
'' CreditNoteProductModUserId,
'' CreditNoteProductModDate,
'' CreditNoteProductDDMSiteId,
'' CreditNoteProductDDMBatch,
*
from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteProductRaw cnp with (nolock)
INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult cnr with (nolock) on cnp.ayo_credit_note_code = cnr.ayo_credit_note_code
INNER JOIN Product p on p.ProductCode = cnp.product_code
INNER JO

select * from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS WITH (NOLOCK)

USE SMSINDONESIA_SUB_PRD;
select InvoiceLegalNumber,SalesOrderReferenceNumber,SALESORDER.* from salesorder WITH (NOLOCK)
inner join invoice  WITH (NOLOCK) on salesorder.salesorderid = invoice.invoice_salesorderid
where salesordercode  IN ('SUB5523038','SUB5523036');
						   
select salesorderreferencenumber from salesorder where salesordercode  IN ('SUB5523038','SUB5523036');

update salesorder
set salesorderreferencenumber = CONCAT('O-',salesorderreferencenumber)
where salesorderreferencenumber= 'SSUB45523007' AND salesordercode  IN ('SUB5523038','SUB5523036');

SELECT * FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS WITH (NOLOCK)

 
SELECT * FROM [dbo].[iSMSBV1_LastRunJob]
UPDATE [dbo].[iSMSBV1_LastRunJob] set lastrun_at = '2024-08-20'

use users
update [dbo].[iSMSBV1_JobLastUpdate] set lastrun_at = '2024-08-20',previousrun_at='2024-08-20'
select * from [dbo].[iSMSBV1_JobLastUpdate] where area='sub'

select top 16 * from [dbo].[iSMSBV1_Logger] order by startjob_date desc


select top 1  invoiceduedate from invoice

select * from salesorder where salesordercode='SUB5523038'