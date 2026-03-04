USE SMSIndonesia_SUB_PRD;
DECLARE @env varchar(3) = 'DEV';
DECLARE @areacode varchar(3) = 'SUB';
DECLARE @dbname varchar(50) = 'SMSINDONESIA_SUB_PRD';
DECLARE @filename varchar(40) = 'transaction_1512_20240902093027.zip';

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
	area_code varchar(3),
    file_name [varchar](40),
	exec_start datetime,
	exec_end datetime,
	msg varchar(max)
);

declare  @so_err varchar(max);
DECLARE @xx_err VARCHAR(MAX);

IF OBJECT_ID('tempdb..#TempRawMovement') IS NOT NULL
BEGIN
	PRINT 'Temporary table exists.'
	TRUNCATE
	TABLE #TempRawMovement;
END
ELSE
BEGIN --DEFINE TABLE
   
    PRINT 'Temporary table does not exist.'
	CREATE TABLE #TempRawMovement (
		purchase_order_code varchar(20),
		salesman_code varchar(32),
		purchase_type varchar(20),
		customer_code varchar(20),
		sales_point_code varchar(20),
		area_code varchar(3),
		price_list_code varchar(30),
		status varchar(10),
		approval_status varchar(1),
		ayo_po_code varchar(20),
		product_code varchar(20),
		quantity int,
		price decimal(19,4)
	);
END

IF OBJECT_ID('tempdb..#TempMovementProductList') IS NOT NULL
BEGIN
    PRINT 'Temporary table exists.'
	TRUNCATE
	TABLE #TempMovementProductList;
END
ELSE
BEGIN
	CREATE TABLE #TempMovementProductList (
		[movement_product_list_id] varchar(36), 
		[movement_product_list_moduserid] varchar(36), 
		[movement_product_list_moddate] varchar(36), 
		[movement_product_list_ddmsiteid] varchar(36), 
		[movement_product_list_ddm_batch] varchar(36), 
		[transaction_ayo_code] varchar(20), 
		[transaction_code] varchar(20), 
		[transaction_type] varchar(20), 
		[transaction_product_code] varchar(20), 
		[area_code] varchar(3)
	)
END
 
IF OBJECT_ID('tempdb..#TempMovementProduct') IS NOT NULL 
BEGIN
    PRINT 'Temporary table TempMovementProduct exists.'
	TRUNCATE TABLE #TempMovementProduct;
END
ELSE
BEGIN
	CREATE TABLE #TempMovementProduct (
		MovementProductId varchar(36), 
		MovementProduct_ProductConversionRuleId varchar(36), 
		MovementProduct_MovementProductListId varchar(36), 
		MovementProductQuantity int,
		MovementProductModUserId varchar(36), 
		MovementProductModDate datetime,
		MovementProductDDMSiteId varchar(36), 
		MovementProductDDMBatch varchar(36),
		PurchaseOrderId varchar(36), 
		AreaCode varchar(3)
	)
END

IF OBJECT_ID('tempdb..#TempSORawMovement') IS NOT NULL
BEGIN
	PRINT 'Temporary table exists.'
	TRUNCATE
	TABLE #TempSORawMovement;
END
ELSE
BEGIN --DEFINE TABLE
   
    PRINT 'Temporary table does not exist.'
	CREATE TABLE #TempSORawMovement (
		sales_order_code varchar(20),
		salesman_code varchar(32),
		sales_type varchar(20),
		customer_code varchar(20),
		sales_point_code varchar(20),
		area_code varchar(3),
		price_list_code varchar(30),
		sales_order_status varchar(10),
		approval_status varchar(1),
		ayo_so_code varchar(20),
		product_code varchar(20),
		quantity int,
		price decimal(19,4)
	);
END

IF OBJECT_ID('tempdb..#TempSOMovementProductList') IS NOT NULL
BEGIN
    PRINT 'Temporary table exists.'
	TRUNCATE
	TABLE #TempSOMovementProductList;
END
ELSE
BEGIN
	CREATE TABLE #TempSOMovementProductList (
		[movement_product_list_id] varchar(36), 
		[movement_product_list_moduserid] varchar(36), 
		[movement_product_list_moddate] varchar(36), 
		[movement_product_list_ddmsiteid] varchar(36), 
		[movement_product_list_ddm_batch] varchar(36), 
		[transaction_ayo_code] varchar(20), 
		[transaction_code] varchar(20), 
		[transaction_type] varchar(20), 
		[transaction_product_code] varchar(20), 
		[area_code] varchar(3)
	)
END
 
IF OBJECT_ID('tempdb..#TempSOMovementProduct') IS NOT NULL 
BEGIN
    PRINT 'Temporary table TempSOMovementProduct exists.'
	TRUNCATE TABLE #TempSOMovementProduct;
END
ELSE
BEGIN
	CREATE TABLE #TempSOMovementProduct (
		MovementProductId varchar(36), 
		MovementProduct_ProductConversionRuleId varchar(36), 
		MovementProduct_MovementProductListId varchar(36), 
		MovementProductQuantity int,
		MovementProductModUserId varchar(36), 
		MovementProductModDate datetime,
		MovementProductDDMSiteId varchar(36), 
		MovementProductDDMBatch varchar(36),
		SalesOrderId varchar(36), 
		AreaCode varchar(3)
	)
END

IF OBJECT_ID('tempdb..#TempMovementData') IS NOT NULL
BEGIN
	TRUNCATE TABLE #TempMovementData
END
ELSE
BEGIN
	CREATE TABLE #TempMovementData(
		MovementId VARCHAR(36), 
		MovementCode VARCHAR(12), 
		MovementDescription VARCHAR(50),
		MovementDate DATETIME, 
		MovementReason VARCHAR(60), 
		MovementStatus VARCHAR(1),
		Movement_CancellationReasonId VARCHAR(36),
		MovementLegalNumber VARCHAR(36), 
		Movement_MovementTypeId VARCHAR(36),
		MovementFrom_MovementEndPointId VARCHAR(36),
		MovementTo_MovementEndPointId VARCHAR(36),
		MovementRedirect_MovementEndPointId VARCHAR(36),
		Movement_TransportCompanyId VARCHAR(36), 
		MovementTransportCompanyVehiclePlateNumber VARCHAR(36),
		MovementTransportCompanyDriverName VARCHAR(60),
		MovementTransportCompanyLicenceNumber VARCHAR(20),
		MovementTransportCompanyContractNumber VARCHAR(30),
		MovementFrom_JourneyId VARCHAR(36), 
		MovementTo_JourneyId VARCHAR(36),
		Movement_SalesOrderId VARCHAR(36), 
		Movement_PurchaseOrderId VARCHAR(36),
		Movement_ReconciliationId VARCHAR(36), 
		MovementParent_MovementId VARCHAR(36),
		MovementPosted VARCHAR(36), 
		MovementPrinted VARCHAR(36),
		MovementModUserId VARCHAR(36), 
		MovementModDate DATETIME,
		MovementDDMSiteId VARCHAR(36), 
		MovementDDMBatch INT,
		MovementIsPostedToItrack BIT, 
		MovementIsPostedAfterCancellation BIT
	)
END

IF OBJECT_ID('tempdb..#TempLogActivityJob') IS NOT NULL
BEGIN
	TRUNCATE TABLE #TempLogActivityJob
END
ELSE
BEGIN
	CREATE TABLE #TempLogActivityJob(
	   area varchar(3),
	   database_name varchar(30),
	   filename varchar(40),
	   table_name varchar(40),
	   action_type varchar(40),
	   descsription varchar(max),
	   created_at datetime
	)
END

BEGIN  
	PRINT 'CALL SP INSERT ISMS SO TEMP'
	exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_SalesOrderTemp] @Environment=@env
	INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_SalesOrder_iSMS','insert','',getdate())
END  
 
BEGIN TRY --INSERT INTO OTHER ACTION
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN TRANSACTION;
	/*Update SO/INVOICE/MOVEMENT*/
	BEGIN TRY --UPDATE APPROVAL STATUS A/R
		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw sor WITH (NOLOCK) where sor.approval_status ='A' and RIGHT(sor.area_code,3)=@areacode )
		BEGIN
			BEGIN --UPDATE SALES ORDER STATUS=A
			PRINT 'UPDATE SALES ORDER APPROCAL STATUS=A FROM AYO'
			UPDATE so 
			SET so.SalesOrderStatus ='E', so.SalesOrderModDate =GETDATE(), so.SalesOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			FROM SalesOrder so  
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
			WHERE RIGHT(b.area_code,3) = @areacode AND so.SalesOrderStatus='C' AND b.approval_status ='A' AND so.SalesOrderStatus <> 'E' 
			PRINT 'UPDATE SALES ORDER APPROCAL STATUS=A FROM AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrder','update','',getdate())

			PRINT 'ADD LOG STATUS SO'
			INSERT INTO SalesOrderStatusLog(SalesOrderStatusLogId,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogStatus,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch)
			select newid() SalesOrderStatusLogId, t.[SalesOrderId] SalesOrderStatusLog_SalesOrderId,t.[SalesOrderStatus] SalesOrderStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' SalesOrderStatusLogModUserId,GETDATE() SalesOrderStatusLogModDate,
			t.SalesOrderDDMSiteId SalesOrderStatusLogDDMSiteId, t.SalesOrderDDMBatch SalesOrderStatusLogDDMBatch
			from (
				SELECT DISTINCT so.[SalesOrderId], so.[SalesOrderStatus],so.SalesOrderDDMSiteId, so.SalesOrderDDMBatch
				FROM SalesOrder so with (nolock)
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b with (nolock) on so.SalesOrderCode = b.sales_order_code 
				WHERE RIGHT(b.area_code,3) = @areacode AND so.SalesOrderStatus='C' AND b.approval_status ='A'
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrderStatusLog','insert','',getdate())

			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=A FROM PRINCIPLE'
			-- UPDATE so 
			-- SET so.SalesOrderStatus ='E', so.SalesOrderModDate =GETDATE(), so.SalesOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			-- FROM SalesOrder so  
			-- CROSS APPLY (
				-- select DISTINCT issor.area_code,issor.approval_status, issor.sales_order_status  from 
				-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b 
				-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor ON
				-- CASE 
					-- WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code  
				-- END =
				-- CASE 
					-- WHEN ISNULL(issor.sales_order_code,'') <> '' THEN b.sales_order_code ELSE b.ayo_so_code 
				-- END
				-- WHERE so.SalesOrderId =b.sales_order_id 
			-- ) tbl
			-- WHERE RIGHT(tbl.area_code,3) = @areacode and tbl.approval_status ='A'  AND so.SalesOrderStatus <> 'E' AND tbl.sales_order_status='C'
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=A FROM PRINCIPLE DONE'
		END
			BEGIN --UPDATE INVOICE STATUS=A
			PRINT 'UPDATE INVOICE APPROVAL STATUS=A FROM AYO'
			UPDATE i 
			SET i.InvoiceStatus = 'I', i.InvoiceModDate =GETDATE(), i.InvoiceModUserId = '512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM Invoice i 
			INNER JOIN SalesOrder so ON so.SalesOrderId  = i.Invoice_SalesOrderId 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
			WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='A' AND i.InvoiceStatus <> 'I' AND b.sales_order_status ='C'
			PRINT 'UPDATE INVOICE APPROVAL STATUS=A FROM AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','',getdate())

			PRINT 'ADD LOG STATUS INVOICE'
			INSERT INTO InvoiceStatusLog(InvoiceStatusLogId,InvoiceStatusLog_InvoiceId,InvoiceStatusLogStatus,InvoiceStatusLogModUserId,InvoiceStatusLogModDate,InvoiceStatusLogDDMSiteId,InvoiceStatusLogDDMBatch)
			select newid() InvoiceStatusLogId, t.[InvoiceId] InvoiceStatusLog_InvoiceId,t.[InvoiceStatus] InvoiceStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' InvoiceStatusLogModUserId,GETDATE() InvoiceStatusLogModDate,
			t.InvoiceDDMSiteId InvoiceStatusLogDDMSiteId, t.InvoiceDDMBatch InvoiceStatusLogDDMBatch
			from (
				SELECT DISTINCT i.[InvoiceId], i.[InvoiceStatus],i.InvoiceDDMSiteId, i.InvoiceDDMBatch
				FROM Invoice i with (nolock)
				INNER JOIN SalesOrder so with (nolock) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b with (nolock) on so.SalesOrderCode = b.sales_order_code 
				WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='A' AND b.sales_order_status ='C'
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','',getdate())

			PRINT 'UPDATE INVOICE APPROCAL STATUS=A'
			-- UPDATE i 
			-- SET i.InvoiceStatus = 'I', i.InvoiceModDate =GETDATE(), i.InvoiceModUserId = '512D0796-EBB6-47A9-9C21-B58DD22E7041'
			-- FROM Invoice i 
			-- CROSS APPLY (
				-- select DISTINCT so.SalesOrderId,b.area_code,b.sales_order_status, b.approval_status FROM 
				-- SalesOrder so
				-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor ON issor.sales_order_id = so.SalesOrderId 
				-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on b.ayo_so_code = issor.ayo_so_code
				-- WHERE so.SalesOrderId  = i.Invoice_SalesOrderId 
			-- ) tbl
			-- WHERE RIGHT(tbl.area_code,3)=@areacode AND tbl.approval_status ='A' AND i.InvoiceStatus <> 'I' AND tbl.sales_order_status ='C'
			PRINT 'UPDATE INVOICE APPROCAL STATUS=A DONE'
		END
			BEGIN --UPDATE PAYMENT
			PRINT 'UPDATE PAYMENT STATUS=A'
			--UPDATE rx
			--SET rx.ReceiptState ='I', rx.ReceiptModDate =GETDATE(), rx.ReceiptModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			--FROM Receipt rx
			--CROSS APPLY (
			--	select DISTINCT ri.ReceiptInvoice_ReceiptId ReceiptId
			--	FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor 
			--	INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderCode = issor.sales_order_code 
			--	INNER JOIN Invoice i WITH (NOLOCK) ON i.Invoice_SalesOrderId  = so.SalesOrderId 
			--	INNER JOIN ReceiptInvoice ri  WITH (NOLOCK)ON ri.ReceiptInvoice_InvoiceId  = i.InvoiceId 
			--	WHERE issor.approval_status ='A' AND RIGHT(issor.area_code,3) = @areacode AND issor.sales_order_status ='C' 
			--) as log_status
			--WHERE rx.ReceiptId = log_status.ReceiptId and rx.ReceiptState <> 'I'
			PRINT 'UPDATE PAYMENT STATUS=A DONE'
		END
			BEGIN --UPDATE MOVEMENT STATUS=A
		   PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM AYO'
		   UPDATE m 
			SET m.MovementStatus = 'E',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM Movement m 
			CROSS APPLY (
				SELECT DISTINCT so.SalesOrderId,issor.approval_status,issor.sales_order_status,right(issor.area_code,3) area_code  FROM SalesOrder so 
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor ON issor.sales_order_code = so.SalesOrderCode 
			) tbl
			WHERE m.Movement_SalesOrderId = tbl.SalesOrderId AND tbl.approval_status= 'A' 
			AND tbl.sales_order_status='C' AND tbl.area_code=@areacode AND m.MovementStatus <> 'E'

		   PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM AYO DONE'
		   INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'movement','update','',getdate())

		   PRINT 'ADD LOG STATUS MOVEMENT'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			select newid() MovementStatusLogId, t.[MovementId] MovementStatusLog_MovementId,t.[MovementStatus] MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,
			t.MovementDDMSiteId MovementStatusLogDDMSiteId, t.MovementDDMBatch MovementStatusLogDDMBatch
			from (
				SELECT DISTINCT m.[MovementId], m.[MovementStatus],m.MovementDDMSiteId, m.MovementDDMBatch
				FROM Movement m WITH (NOLOCK)
				CROSS APPLY (
					SELECT DISTINCT so.SalesOrderId,issor.approval_status,issor.sales_order_status,right(issor.area_code,3) area_code  
					FROM SalesOrder so WITH (NOLOCK)
					INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor WITH (NOLOCK) ON issor.sales_order_code = so.SalesOrderCode 
				) tbl
				WHERE m.Movement_SalesOrderId = tbl.SalesOrderId AND tbl.approval_status= 'A' 
				AND tbl.sales_order_status='C' AND tbl.area_code=@areacode
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'movementstatuslog','insert','',getdate())
		   PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM PRINCIPLE'

			-- UPDATE m 
			-- SET m.MovementStatus = 'E',
				-- m.MovementModDate = GETDATE(), 
				-- m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
			-- FROM Movement m 
			-- CROSS APPLY (
				-- SELECT DISTINCT so.SalesOrderId,issor.approval_status,issor.sales_order_status,right(issor.area_code,3) area_code  
				-- FROM SalesOrder so 
				-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor2 on issor2.sales_order_id = so.SalesOrderId 
				-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor ON issor.ayo_so_code  = issor2.ayo_so_code  
			-- ) tbl
			-- WHERE m.Movement_SalesOrderId = tbl.SalesOrderId AND tbl.approval_status= 'A' AND tbl.sales_order_status='C' AND tbl.area_code=@areacode
			PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM PRINCIPLE DONE'
		END
		END

		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw sor WITH (NOLOCK) where sor.approval_status ='R' and RIGHT(sor.area_code,3)=@areacode )
		BEGIN
			BEGIN --UPDATE SALES ORDER STATUS=R
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=R'
			UPDATE so 
			SET so.SalesOrderStatus ='X', so.SalesOrderModDate =GETDATE(), so.SalesOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
			so.SalesOrder_CancellationReasonId = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			FROM SalesOrder so  
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
			WHERE RIGHT(b.area_code,3) = @areacode AND b.sales_order_status='C' AND b.approval_status ='R' AND so.SalesOrderStatus <> 'X'
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=R DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'salesorder','update','update approval status',getdate())

			PRINT 'ADD LOG STATUS SALES ORDER'
			INSERT INTO SalesOrderStatusLog(SalesOrderStatusLogId,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogStatus,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch)
			select newid() SalesOrderStatusLogId, t.[SalesOrderId] SalesOrderStatusLog_SalesOrderId,t.[SalesOrderStatus] SalesOrderStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' SalesOrderStatusLogModUserId,GETDATE() SalesOrderStatusLogModDate,
			t.SalesOrderDDMSiteId SalesOrderStatusLogDDMSiteId, t.SalesOrderDDMBatch SalesOrderStatusLogDDMBatch
			from (
				SELECT DISTINCT so.[SalesOrderId], so.[SalesOrderStatus],so.SalesOrderDDMSiteId, so.SalesOrderDDMBatch
				FROM SalesOrder so with (nolock)
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b with (nolock) on so.SalesOrderCode = b.sales_order_code 
				WHERE RIGHT(b.area_code,3) = @areacode AND b.sales_order_status='C' AND b.approval_status ='R'
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrderStatusLog','insert','',getdate())
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=R, AYO'
			-- UPDATE so 
			-- SET so.SalesOrderStatus ='X', so.SalesOrderModDate =GETDATE(), so.SalesOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
			-- so.SalesOrder_CancellationReasonId = tbl.CancellationReasonId 
			-- FROM SalesOrder so 
			-- OUTER APPLY(
			   -- SELECT DISTINCT c.sales_order_id,b.sales_order_status,b.approval_status, RIGHT(b.area_code,3) area_code, cr.CancellationReasonId 
			   -- FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b
			   -- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult c ON b.ayo_so_code = c.ayo_so_code 
			   -- LEFT join CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)  
			-- ) tbl
			-- WHERE so.SalesOrderId = tbl.sales_order_id AND tbl.sales_order_status='X' and tbl.approval_status='R' and so.SalesOrderStatus <> 'X' and tbl.area_code=@areacode
			PRINT 'UPDATE SALES ORDER APPROVAL STATUS=R, AYO DONE'
		END
		
		BEGIN --UPDATE INVOICE STATUS=R
			PRINT 'UPDATE INVOICE APPROCAL STATUS=R'
			UPDATE i 
			SET i.InvoiceStatus = 'X', i.InvoiceModDate =GETDATE(), i.InvoiceModUserId = '512D0796-EBB6-47A9-9C21-B58DD22E7041',
			i.Invoice_CancellationReasonId = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			FROM Invoice i 
			INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
			WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='R' AND i.InvoiceStatus <> 'X' AND b.sales_order_status ='C'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','update approval reject',getdate())
			PRINT 'UPDATE INVOICE APPROCAL STATUS=R DONE'

			PRINT 'UPDATE OUTSTANDING AMOUNT'
			-- UPDATE cn 
			-- set cn.CreditNoteOutStandingAmountDocCur = ISNULL(cn.CreditNoteOutStandingAmountDocCur,0)+isnull(tbl.allocated_amount,0)
			-- from CreditNote cn 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,cn.CreditNoteCode credit_note_code
			-- 	FROM Invoice i  WITH (NOLOCK)
			-- 	INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
			-- 	INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_InvoiceId = i.InvoiceId
			-- 	INNER JOIN CreditNote cn WITH (NOLOCK) on cn.CreditNoteId = cni.CreditNoteInvoice_CreditNoteId
			-- 	WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='R' AND i.InvoiceStatus = 'X' AND b.sales_order_status ='C'
			-- 	GROUP BY cn.CreditNoteCode
			-- ) tbl 
			-- WHERE RTRIM(cn.CreditNoteCode) = tbl.credit_note_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','outstanding',getdate())

			-- UPDATE i
			-- SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) + ISNULL(tbl.allocated_amount,0)
			-- FROM Invoice i 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,i.InvoiceCode invoice_code
			-- 	FROM Invoice i WITH (NOLOCK)
			-- 	INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
			-- 	INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_InvoiceId = i.InvoiceId
			-- 	WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='R' AND i.InvoiceStatus = 'X' AND b.sales_order_status ='C'
			-- 	GROUP BY i.InvoiceCode
			-- ) tbl
			-- where RTRIM(i.InvoiceCode)  = tbl.invoice_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','outstanding',getdate())
			
			PRINT 'UPDATE OUTSTANDING AMOUNT DONE'

			PRINT 'DELETE CreditNoteInvoice'
			DELETE FROM CreditNoteInvoice
			WHERE CreditNoteInvoice_InvoiceId IN(
				SELECT DISTINCT i.InvoiceId 
				FROM Invoice i WITH (NOLOCK)
				INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
				WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='R' AND i.InvoiceStatus = 'X' AND b.sales_order_status ='C'
			)

			-- UPDATE ri 
			-- set ri.ReceiptOutstandingAmountDocCur = ISNULL(ri.ReceiptOutstandingAmountDocCur,0)+isnull(tbl.allocated_amount,0),
			-- ri.ReceiptModDate  = GETDATE(), ri.ReceiptModUserId  ='EA8DA450-4564-4359-9D08-DCDB3591AD16'
			-- from Receipt ri 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	SUM(rix.ReceiptInvoiceInvoiceAmountDocCur) allocated_amount,rx.ReceiptCode receipt_code
			-- 	FROM Invoice i WITH (NOLOCK)
			-- 	INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
			-- 	INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code
			-- 	INNER JOIN ReceiptInvoice rix WITH (NOLOCK) ON rix.ReceiptInvoice_InvoiceId = i.InvoiceId 
			-- 	INNER JOIN Receipt rx WITH (NOLOCK) on rx.ReceiptId = rix.ReceiptInvoice_ReceiptId
			-- 	WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='R' AND i.InvoiceStatus = 'X' AND b.sales_order_status ='C'
			-- 	GROUP BY rx.ReceiptCode
			-- ) tbl 
			-- WHERE RTRIM(ri.ReceiptCode) = tbl.receipt_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Receipt','update','',getdate())
			--select * from ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr

			-- UPDATE i
			-- SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) + ISNULL(tbl.allocated_amount,0)
			-- FROM Invoice i 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	SUM(rix.ReceiptInvoiceInvoiceAmountDocCur) allocated_amount,i.InvoiceCode invoice_code
			-- 	FROM Invoice i WITH (NOLOCK)
			-- 	INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
			-- 	INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code
			-- 	INNER JOIN ReceiptInvoice rix WITH (NOLOCK) ON rix.ReceiptInvoice_InvoiceId = i.InvoiceId 
			-- 	WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='R' AND i.InvoiceStatus = 'X' AND b.sales_order_status ='C'
			-- 	GROUP BY i.InvoiceCode
			-- ) tbl
			-- where RTRIM(i.InvoiceCode)  = tbl.invoice_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','',getdate())

			PRINT 'DELETE ReceiptInvoice'
			DELETE FROM ReceiptInvoice 
			Where ReceiptInvoice_InvoiceId IN(
				SELECT DISTINCT i.InvoiceId 
				FROM Invoice i WITH (NOLOCK)
				INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderId  = i.Invoice_SalesOrderId 
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
				WHERE RIGHT(b.area_code,3)=@areacode AND b.approval_status ='R' AND i.InvoiceStatus = 'X' AND b.sales_order_status ='C'
			)

		END
		BEGIN --UPDATE MOVEMENT STATUS=R
			UPDATE m 
			SET m.MovementStatus = 'R',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
				M.MOVEMENT_CancellationReasonId = 'AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			FROM 
			Movement m 
			CROSS APPLY (
				SELECT DISTINCT so.SalesOrderId  ,b.sales_order_code,b.approval_status,b.sales_order_status, RIGHT(b.area_code,3) area_code 
				FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b  
				INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderCode = b.sales_order_code 
			) tbl
			WHERE m.Movement_SalesOrderId = tbl.SalesOrderId AND tbl.sales_order_status='C' AND 
			LEFT(tbl.sales_order_code,3) = @areacode AND m.MovementStatus <> 'R' and tbl.approval_status='R'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','update','movement reject',getdate())
			
			PRINT 'ADD LOG STATUS SALES ORDER'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			select newid() MovementStatusLogId, t.[MovementId] MovementStatusLog_MovementId,t.[MovementStatus] MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,
			t.MovementDDMSiteId MovementStatusLogDDMSiteId, t.MovementDDMBatch MovementStatusLogDDMBatch
			from (
				SELECT DISTINCT m.[MovementId], m.[MovementStatus],m.MovementDDMSiteId, m.MovementDDMBatch
				FROM Movement m WITH (NOLOCK)
				CROSS APPLY (
					SELECT DISTINCT so.SalesOrderId  ,b.sales_order_code,b.approval_status,b.sales_order_status, RIGHT(b.area_code,3) area_code 
					FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b  WITH (NOLOCK)
					INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderCode = b.sales_order_code 
				) tbl
				WHERE m.Movement_SalesOrderId = tbl.SalesOrderId AND tbl.sales_order_status='C' AND 
				LEFT(tbl.sales_order_code,3) = @areacode AND tbl.approval_status='R'
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
		END
		END
		
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in UPDATE APPROVAL STATUS A/R: ' + @areacode + ' '+ ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY -- NO 2: INSERT INTO SALES ORDER
		PRINT 'INSERT INTO SALES ORDER'
		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor WITH (NOLOCK) where ISNULL(issor.sales_order_code,'') = '' and RIGHT(issor.area_code,3)=@areacode)
		BEGIN
			INSERT INTO dbo.SalesOrder(SalesOrderId,SalesOrderCode ,SalesOrder_BusnOperationSiteId ,SalesOrder_CustomerId ,SalesOrderDelivery_CustomerId ,SalesOrderBilling_CustomerId ,SalesOrderPaying_CustomerId ,SalesOrder_SalesTypeId ,SalesOrder_MovementTypeId ,SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate ,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,SalesOrder_PriceListId ,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,SalesOrderStatus ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID)
			SELECT CAST(c.SalesOrderId AS UNIQUEIDENTIFIER) SalesOrderId,SalesOrderCode ,CAST(SalesOrder_BusnOperationSiteId AS UNIQUEIDENTIFIER) SalesOrder_BusnOperationSiteId ,CAST(SalesOrder_CustomerId AS UNIQUEIDENTIFIER)SalesOrder_CustomerId ,CAST(SalesOrderDelivery_CustomerId AS UNIQUEIDENTIFIER)SalesOrderDelivery_CustomerId ,CAST(SalesOrderBilling_CustomerId AS UNIQUEIDENTIFIER)SalesOrderBilling_CustomerId ,CAST(SalesOrderPaying_CustomerId AS UNIQUEIDENTIFIER)SalesOrderPaying_CustomerId ,CAST(SalesOrder_SalesTypeId AS UNIQUEIDENTIFIER)SalesOrder_SalesTypeId ,CAST(SalesOrder_MovementTypeId AS UNIQUEIDENTIFIER) SalesOrder_MovementTypeId ,CAST(SalesOrder_ContactId AS UNIQUEIDENTIFIER)SalesOrder_ContactId ,SalesOrderOrderDate ,SalesOrderDeliveryDate,SalesOrderDeliveryType ,SalesOrderMinimumConfirmationPercentage ,SalesOrderMinimumDeliveryPercentage ,SalesOrderMinimumCreditPercentage ,SalesOrderIsMultipleShipment ,SalesOrderDiscountFor ,SalesOrderPriceListFor ,SalesOrderCreditLimitFrom ,SalesOrderDocumentCurrencyFrom ,SalesOrderReferenceNumber ,SalesOrderPaymentTermFrom ,SalesOrderLicenseDateFrom ,SalesOrderBlockCustomerFrom ,CAST(SalesOrder_CancellationReasonId AS UNIQUEIDENTIFIER) SalesOrder_CancellationReasonId ,SalesOrder_ReasonId ,SalesOrderOriginal_CurrencyId ,SalesOrderDocument_CurrencyId ,SalesOrderBase_CurrencyId ,SalesOrderSndBase_CurrencyId ,CAST(SalesOrder_PriceListId AS UNIQUEIDENTIFIER) SalesOrder_PriceListId,SalesOrder_PaymentTermId ,SalesOrderNetAmountDocCur ,SalesOrderNetAmountBasCur ,SalesOrderNetAmountSbsCur ,SalesOrder_VisitId ,SalesOrder_GroupInvoiceId ,c.SalesOrderStatus ,SalesOrderModUserId ,SalesOrderModDate ,SalesOrderDDMSiteId ,SalesOrderDDMBatch ,SalesOrderIsPostedToITrack ,SalesOrderIsPostedAfterCancellation ,SalesOrderConfirmationNumber ,SalesOrderIsRequestForCancellation ,SalesOrderConfirmationNumberBlockedCustomer ,SalesOrderIsBackOfficePreOrderSales ,SalesOrderDSDRevision ,SalesOrder_iPADOrderID,SalesOrder_BookingID
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code 
			WHERE ISNULL(a.sales_order_code,'') ='' AND a.sales_order_status IN ('C','E') AND RIGHT(a.area_code,3)= @areacode 
			AND NOT EXISTS (
				SELECT 1 FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderResult] x WITH (NOLOCK) where x.sales_order_code = c.salesordercode
			)
			
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrder','insert','',getdate())
		END
		PRINT 'INSERT INTO SALES ORDER DONE'
		
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
		PRINT ERROR_MESSAGE()
        set @so_err  = 'Error in logic insert into salesorder: ' + @areacode + ' '+ ERROR_MESSAGE();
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
        set @so_err  = 'Error in logic COUNTER salesorder: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY -- ADD LOG SALES ORDER
		PRINT 'ADD LOG SALES ORDER'
		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor WITH (NOLOCK) where ISNULL(issor.sales_order_code,'') = '' and RIGHT(issor.area_code,3)=@areacode)
		BEGIN
			;WITH SalesOrderLog As (
			SELECT DISTINCT STATE AS SalesOrderStatusLogStatus, SalesOrder.SalesOrderId AS SalesOrderStatusLog_SalesOrderId, 'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS SalesOrderStatusLogModUserId, ModDate AS SalesOrderStatusLogModDate, 
			SalesOrder.SalesOrderDDMSiteId AS SalesOrderStatusLogDDMSiteId, SalesOrder.SalesOrderDDMBatch AS SalesOrderStatusLogDDMBatch,
			CustomerType.CustomerTypeCode,isms.SalesOrderCode
			FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS isms
			OUTER APPLY (
				SELECT 'C' STATE, getdate() ModDate
				--UNION SELECT 'C', dateadd(s, 1, getdate()) ModDate
				--UNION SELECT 'S', dateadd(s, 2, getdate()) ModDate
				--UNION SELECT 'E', dateadd(s, 3, getdate()) ModDate
			) [STATUS]
			LEFT JOIN dbo.SalesOrder with (nolock) ON SalesOrder.SalesOrderId = isms.SalesOrderId
			INNER JOIN dbo.Customer with (nolock) ON Customer.CustomerId = SalesOrder.SalesOrder_CustomerId
			INNER JOIN dbo.CustomerType with (nolock) ON CustomerType.CustomerTypeId = Customer.Customer_CustomerTypeId
			)
			INSERT INTO dbo.SalesOrderStatusLog(SalesOrderStatusLogId,SalesOrderStatusLogStatus,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch)
			Select newid(),'C' SalesOrderStatusLogStatus,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch from SalesOrderLog
			WHERE 
			LEFT(SalesOrderLog.SalesOrderCode,3) = @areacode
			AND ((CustomerTypeCode IN ('GT', 'LAMPHOP') AND SalesOrderStatusLogStatus IN ('O', 'C', 'S', 'E')) 
			OR (CustomerTypeCode NOT IN ('GT', 'LAMPHOP') AND salesOrderStatusLogStatus IN ('O', 'C')) 
			OR (SalesOrderStatusLogStatus IN ('O', 'C', 'S')))

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'salesorderstatuslog','insert','',getdate())
		END
		
		PRINT 'ADD LOG SALES ORDER SUCCESS'

	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic insert into SalesOrderStatusLog: ' + @areacode + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;
 
	BEGIN --INSERT TO SALESORDER HISTORY LINK AYO
		PRINT 'INSERT TO SALESORDER HISTORY LINK AYO'
		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor WITH (NOLOCK) where ISNULL(issor.sales_order_code,'') = '' and RIGHT(issor.area_code,3)=@areacode)
		BEGIN
 			;WITH temp_salesorder_result as ( 
				SELECT ROW_NUMBER() OVER ( ORDER BY c.SalesOrderCode ) AS RowNum,c.SalesOrderId, c.SalesOrderCode, a.[salesman_code], a.[salesman_name], a.[bppb_number], a.[sales_type], a.[customer_code], a.[sales_point_code], a.[area_code], a.[sales_order_date], a.[delivery_date], a.[price_list_code], a.[sales_order_net_amount], a.[sales_order_status], a.[cancellation_reason], a.[confirmation_no_block_customer], a.[sales_order_ipad_order_id], a.[sales_order_booking_id], a.[approval_status], a.[ayo_so_code], a.[updated_at], a.[csv_filename], a.[file_sequence],@dbname dbname,1 exec_success
				FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderRaw] a WITH (NOLOCK)
				--LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b WITH (NOLOCK) on a.ayo_so_code = b.ayo_so_code
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS c WITH (NOLOCK) on c.Ayo_SalesOrderCode = a.ayo_so_code
				--WHERE ISNULL(b.ayo_so_code,'') = '' AND ISNULL(c.SalesOrderCode,'') <> '' AND RIGHT(a.area_code,3)= @areacode;
				WHERE a.sales_order_status IN ('C','E') AND ISNULL(c.SalesOrderCode,'') <> ''  and ISNULL(a.ayo_so_code,'') <>'' AND RIGHT(a.area_code,3)= @areacode
				AND NOT EXISTS (
					select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderResult] with (nolock) where [sales_order_code] = c.SalesOrderCode
				)
			)
			INSERT INTO ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderResult] (sales_order_id,[sales_order_code], [salesman_code], [salesman_name], [bppb_number], [sales_type], [customer_code], [sales_point_code], [area_code], [sales_order_date], [delivery_date], [price_list_code], [sales_order_net_amount], [sales_order_status], [cancellation_reason], [confirmation_no_block_customer], [sales_order_ipad_order_id], [sales_order_booking_id], [approval_status], [ayo_so_code], [updated_at], [csv_filename], [file_sequence],dbname,exec_success)
			select SalesOrderId,SalesOrderCode,[salesman_code],[salesman_name],[bppb_number],[sales_type],[customer_code],[sales_point_code],[area_code],[sales_order_date],[delivery_date],[price_list_code],[sales_order_net_amount],[sales_order_status],[cancellation_reason],[confirmation_no_block_customer],[sales_order_ipad_order_id],[sales_order_booking_id],[approval_status],[ayo_so_code],[updated_at],[csv_filename],[file_sequence],dbname,exec_success
			from temp_salesorder_result --where RowNum>= (@page * @batch) AND RowNum < ((@page+1) * @batch)

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_SalesOrderRaw','insert','',getdate())
		END
		
		PRINT 'INSERT TO SALESORDER HISTORY LINK AYO DONE'
	END

	BEGIN TRY --UPDATE SO CANCEL
		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor WITH (NOLOCK) where issor.sales_order_status='X' and RIGHT(issor.area_code,3)=@areacode)
		BEGIN
			BEGIN --UPDATE SO CANCEL
			PRINT 'UPDATE SO CANCEL AYO'
			UPDATE so
			SET so.SalesOrderStatus= b.sales_order_status, so.salesordermoddate=GETDATE(),so.SalesOrderModUserId='EA8DA450-4564-4359-9D08-DCDB3591AD16',
			so.SalesOrder_CancellationReasonId = cr.CancellationReasonId
			FROM SalesOrder so
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on so.SalesOrderCode = b.sales_order_code 
			LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			WHERE RIGHT(b.area_code,3) = @areacode AND b.sales_order_status='X' AND so.SalesOrderStatus <> 'X'
			PRINT 'UPDATE SO CANCEL AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrder','update','sales order canceled',getdate())

			PRINT 'UPDATE SO CANCEL PRINCIPLE'
			UPDATE so
			SET so.SalesOrderStatus= b.sales_order_status, so.salesordermoddate=GETDATE(),so.SalesOrderModUserId='EA8DA450-4564-4359-9D08-DCDB3591AD16',
			so.SalesOrder_CancellationReasonId = cr.CancellationReasonId
			FROM SalesOrder so
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult a on a.sales_order_id = so.SalesOrderId 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b on b.ayo_so_code  = a.ayo_so_code  
			LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			WHERE RIGHT(b.area_code,3) = @areacode AND b.sales_order_status='X' AND so.SalesOrderStatus <> 'X' 
			PRINT 'UPDATE SO CANCEL PRINCIPLE DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrder','update','sales order canceled principle',getdate())

			PRINT 'ADD LOG STATUS'
			INSERT INTO SalesOrderStatusLog(SalesOrderStatusLogId,SalesOrderStatusLogStatus,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch)
			SELECT newid() SalesOrderStatusLogId, 'X' SalesOrderStatusLogStatus, so.SalesOrderId SalesOrderStatusLog_SalesOrderId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' SalesOrderStatusLogModUserId, GETDATE() SalesOrderStatusLogModDate,SiteInfo.SiteInfo_DDMSiteId SalesOrderStatusLogDDMSiteId, SiteInfo.SiteInfoDDMBatch SalesOrderStatusLogDDMBatch 
			FROM SalesOrder so WITH (NOLOCK)
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b WITH (NOLOCK) on b.sales_order_code = so.SalesOrderCode 
			INNER JOIN SiteInfo WITH (NOLOCK) ON RIGHT(SiteInfoDDMSiteDescription,3) = @areacode
			WHERE b.sales_order_status='X' AND RIGHT(b.area_code,3) =@areacode 

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrderStatusLog','insert','',getdate())
		END

			BEGIN --UPDATE MOVEMENT CANCEL
			PRINT 'UPDATE MOVEMENT CANCEL AYO'
			UPDATE m 
			SET m.MovementStatus = 'R',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
				m.Movement_CancellationReasonId = tbl.CancellationReasonId
			FROM 
			Movement m 
			CROSS APPLY (
				SELECT DISTINCT so.SalesOrderId  ,b.sales_order_code,b.approval_status,b.sales_order_status,cr.CancellationReasonId, RIGHT(b.area_code,3) area_code 
				FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b  
				INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderCode = b.sales_order_code 
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			) tbl
			WHERE m.Movement_SalesOrderId = tbl.SalesOrderId AND tbl.sales_order_status='X' AND 
			LEFT(tbl.sales_order_code,3) = @areacode AND m.MovementStatus <> 'R'
			PRINT 'UPDATE MOVEMENT CANCEL AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'movement','update','movement canceled',getdate())

			PRINT 'UPDATE MOVEMENT CANCEL PRINCIPAL'
			UPDATE m 
			SET m.MovementStatus = 'R',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
				m.Movement_CancellationReasonId = tbl.CancellationReasonId
			FROM 
			Movement m 
			CROSS APPLY (
				SELECT DISTINCT so.SalesOrderId  ,b.sales_order_code,b.approval_status,b.sales_order_status,cr.CancellationReasonId, RIGHT(b.area_code,3) area_code 
				FROM ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw b  
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor ON issor.ayo_so_code = b.ayo_so_code  
				INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderCode = b.sales_order_code 
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			) tbl
			WHERE m.Movement_SalesOrderId = tbl.SalesOrderId AND tbl.sales_order_status='X' AND 
			LEFT(tbl.sales_order_code,3) = @areacode AND m.MovementStatus <> 'R'
			PRINT 'UPDATE MOVEMENT CANCEL PRINCIPAL DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','update','movement canceled principal',getdate())

			PRINT 'INSERT LOG'
			INSERT INTO MovementStatusLog (MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate ,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			SELECT NewID() MovementStatusLogId, m.MovementId MovementStatusLog_MovementId, 'R' MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,so.SalesOrderDDMSiteId MovementStatusLogDDMSiteId,so.SalesOrderDDMBatch MovementStatusLogDDMBatch
			FROM Movement m with (NOLOCK)
			inner join SalesOrder so with (NOLOCK) on so.SalesOrderId  = m.Movement_SalesOrderId 
			inner JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor with (NOLOCK) ON issor.sales_order_code = so.SalesOrderCode 
			WHERE RIGHT(issor.area_code,3)=@areacode 

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
		END
		END
		
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic Cancel Movement: ' + @areacode + ' ' + ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	-- BEGIN TRY -- ADD LOG SALES ORDER
		-- PRINT 'ADD LOG SALES ORDER'
	 
		-- INSERT INTO dbo.SalesOrderStatusLog(SalesOrderStatusLogId,SalesOrderStatusLogStatus,SalesOrderStatusLog_SalesOrderId,SalesOrderStatusLogModUserId,SalesOrderStatusLogModDate,SalesOrderStatusLogDDMSiteId,SalesOrderStatusLogDDMBatch)
		-- Select newid() SalesOrderStatusLogId,'C' SalesOrderStatusLogStatus, so.SalesOrderId SalesOrderStatusLog_SalesOrderId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' SalesOrderStatusLogModUserId,GETDATE() SalesOrderStatusLogModDate,so.SalesOrderDDMSiteId ,so.SalesOrderDDMBatch  
		-- FROM SalesOrder so
		-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult b on so.SalesOrderId  = b.sales_order_id 
		-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw r on 
		-- CASE 
			-- WHEN ISNULL(r.sales_order_code,'') <> '' THEN r.sales_order_code ELSE r.ayo_so_code  
		-- END = 
		-- CASE 
			-- WHEN ISNULL(r.sales_order_code,'') <> '' THEN b.sales_order_code ELSE b.ayo_so_code 
		-- END
		-- where RIGHT(r.area_code,3) = @areacode  
		-- PRINT 'ADD LOG SALES ORDER SUCCESS'
	-- END TRY
	-- BEGIN CATCH
        -- -- Custom error message for the log table insert
        -- set @xx_err = 'Error in logic insert into SalesOrderStatusLog: ' + ERROR_MESSAGE(); 
        -- THROW 50000, @xx_err, 1;
    -- END CATCH;

	BEGIN TRY --INSERT SALES ORDER ITEM
	    PRINT 'INSERT SALES ORDER ITEM'
		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor WITH (NOLOCK) where RIGHT(issor.area_code,3)=@areacode)
		BEGIN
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
				FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderResult] sor WITH (NOLOCK)
				INNER JOIN SalesOrder sox WITH (NOLOCK) ON sox.SalesOrderCode = sor.sales_order_code
				INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderProductRaw] sopr on sopr.ayo_so_code = sor.ayo_so_code
				INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor on sopr.ayo_so_code = issor.ayo_so_code
				INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrder_iSMS so WITH (NOLOCK) On So.SalesOrderCode = sor.sales_order_code
				--LEFT JOIN SalesOrderProduct sop WITH (NOLOCK) on sop.SalesOrderProduct_SalesOrderId = sox.SalesOrderId
				INNER JOIN Product p with (nolock) on p.productcode = sopr.product_code
				INNER JOIN ProductConversionRule pr with (nolock) ON p.ProductId = pr.ProductConversionRule_ProductId 
				INNER JOIN UnitOfMeasure UOM with (nolock) ON pr.ProductConversionRule_UnitOfMeasureId = UOM.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
				LEFT JOIN PriceListProduct PP with (nolock) ON pr.ProductConversionRuleId = pp.PriceListProduct_ProductConversionRuleId AND pp.PriceListProduct_PriceListId = SO.SalesOrder_PriceListId
				WHERE RIGHT(sor.area_code,3) = @areacode and sor.sales_order_status ='C' and ISNULL(sopr.sales_order_code,'') ='' and issor.sales_order_status <> 'X'
				AND NOT EXISTS (
					SELECT 1 FROM SalesOrderProduct sop WHERE sop.SalesOrderProduct_SalesOrderId = sox.SalesOrderId 
				)
				INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'SalesOrderProduct','insert','',getdate())
		END
				
		 PRINT 'INSERT SALES ORDER ITEM DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @xx_err = 'Error in logic INSERT SALES ORDER ITEM: ' + @areacode +  ERROR_MESSAGE(); 
        THROW 50000, @xx_err, 1;
    END CATCH;

	BEGIN TRY --CALL SP INSERT ISMS SO INVOICE TEMP
		PRINT 'CALL SP INSERT ISMS SO INVOICE TEMP'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_SalesOrderInvoiceTemp] @Environment=@env
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_SalesOrderInvoice_iSMS','insert','',getdate())
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP INSERT ISMS SO INVOICE TEMP: '+ @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT SO INVOICE
		PRINT 'INSERT INVOICE'
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] soir where ISNULL(soir.invoice_code,'') ='' AND SUBSTRING(soir.invoice_legal_number,2,3)=@areacode)
		BEGIN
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
			FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] tmp WHERE ISNULL(tmp.AyoInvoiceCodeTrans,'') = '' and tmp.AreaCode=@areacode
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','insert','',getdate())
		END
		 
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in logic INSERT into [iNVOICE]: ' + @areacode + ' ' + ERROR_MESSAGE(); 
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
		set @xx_err = 'Error in UPDATE COUNTER [iNVOICE]: ' + @areacode + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --INSERT LOGGER INVOICE STATUS
		PRINT 'INSERT LOGGER INVOICE STATUS'
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] soir where ISNULL(soir.invoice_code,'') ='' AND SUBSTRING(soir.invoice_legal_number,2,3)=@areacode)
		BEGIN
			INSERT INTO invoicestatuslog (InvoiceStatusLogId,InvoiceStatusLogStatus,InvoiceStatusLog_InvoiceId,InvoiceStatusLog_GroupInvoiceId,InvoiceStatusLogModUserId,InvoiceStatusLogModDate,InvoiceStatusLogDDMSiteId,InvoiceStatusLogDDMBatch)
			SELECT newid() AS InvoiceStatusLogId,
			STATUS.STATE AS InvoiceStatusLogStatus,
			i.invoiceid AS InvoiceStatusLog_InvoiceId,
			NULL AS InvoiceStatusLog_GroupInvoiceId,
			'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS InvoiceStatusLogModUserId,
			STATUS.ModDate AS InvoiceStatusLogModDate,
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
			) 
			STATUS
			WHERE 
			ISNULL(isms_i.AyoInvoiceCodeTrans,'') = '' AND ( 
			(ct.CustomerTypeCode IN ('GT','LAMPHOP') AND s.SalesOrderReferenceNumber IS NOT NULL AND STATUS.STATE IN ('O','I'))
			OR (ct.CustomerTypeCode NOT IN ('GT','LAMPHOP') AND s.SalesOrderReferenceNumber IS NOT NULL AND STATUS.STATE IN ('O'))
			OR (s.SalesOrderReferenceNumber IS NULL AND STATUS.STATE IN ('O')))

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'InvoiceStatusLog','insert','',getdate())
		END
		
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [iSMSBV1_SalesOrderInvoiceResult]: ' + @areacode + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --INSERT INTO INVOICE LINK
		PRINT 'INSERT INTO INVOICE LINK'
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] i WHERE ISNULL(i.invoice_code,'') ='' AND i.status <> 'X' and SUBSTRING(i.invoice_legal_number,2,3)=@areacode)
		BEGIN
			INSERT INTO ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceResult](invoice_id,[invoice_code], [sales_order_code], [sales_type], [invoice_legal_number], [customer_code], [invoice_issue_date], [price_list_code], [invoice_net_amount], [status], [cancellation_reason], [ayo_invoice_code], [updated_at], [csv_filename], [file_sequence],area_code)
			SELECT DISTINCT tmp.InvoiceId, tmp.InvoiceCode invoice_code, tmp.SalesOrderCode sales_order_code, i.[sales_type], i.[invoice_legal_number], i.[customer_code], i.[invoice_issue_date], i.[price_list_code], i.[invoice_net_amount], i.[status], i.[cancellation_reason], i.[ayo_invoice_code], i.[updated_at], i.[csv_filename], i.[file_sequence], RIGHT(tmp.AreaCode,3) area_code
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] i
			INNER JOIN ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceProductRaw] iprod on i.ayo_invoice_code = iprod.ayo_invoice_code
			LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_SalesOrderInvoice_iSMS] tmp WITH (NOLOCK) on tmp.AyoInvoiceCode = i.ayo_invoice_code
			WHERE rtrim(tmp.AreaCode) = @areacode AND ISNULL(tmp.AyoInvoiceCodeTrans,'') = '' AND i.status <> 'X'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_SalesOrderInvoiceResult','insert','',getdate())
		END
		PRINT 'INSERT INTO INVOICE LINK DONE'
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [iSMSBV1_SalesOrderInvoiceResult]: ' + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --UPDATE STATUS INVOICE CANCEL
		PRINT 'UPDATE STATUS INVOICE CANCEL'
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] soir where soir.status='X' AND SUBSTRING(soir.invoice_legal_number,2,3) =@areacode)
		BEGIN
			Update i 
			SET i.InvoiceStatus = issoir.status , i.InvoiceModDate = GETDATE(), i.InvoiceModUserId ='EA8DA450-4564-4359-9D08-DCDB3591AD16',
			i.Invoice_CancellationReasonId = cr.CancellationReasonId 
			from Invoice i 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir ON i.InvoiceLegalNumber = issoir.invoice_legal_number 
			LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(issoir.cancellation_reason) 
			WHERE issoir.status ='X' and i.InvoiceStatus <> 'X'  and LEFT(issoir.sales_order_code,3) =@areacode
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','invoice canceled',getdate())


			INSERT INTO InvoiceStatusLog(InvoiceStatusLogId,InvoiceStatusLogStatus,InvoiceStatusLog_InvoiceId,InvoiceStatusLog_GroupInvoiceId,InvoiceStatusLogModUserId,InvoiceStatusLogModDate,InvoiceStatusLogDDMSiteId,InvoiceStatusLogDDMBatch) 
			SELECT NEWID() InvoiceStatusLogId,issoir.status InvoiceStatusLogStatus, i.InvoiceId InvoiceStatusLog_InvoiceId,NULL InvoiceStatusLog_GroupInvoiceId, 'EA8DA450-4564-4359-9D08-DCDB3591AD16' InvoiceStatusLogModUserId,GETDATE() InvoiceStatusLogModDate, i.InvoiceDDMSiteId InvoiceStatusLogDDMSiteId, i.InvoiceDDMBatch InvoiceStatusLogDDMBatch
			FROM Invoice i WITH (NOLOCK)
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir WITH (NOLOCK) ON i.InvoiceLegalNumber = issoir.invoice_legal_number 
			WHERE issoir.status ='X' and LEFT(issoir.sales_order_code,3) =@areacode
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'InvoiceStatusLog','insert','',getdate())

			-- UPDATE ri 
			-- set ri.ReceiptOutstandingAmountDocCur = ISNULL(ri.ReceiptOutstandingAmountDocCur,0)+isnull(tbl.allocated_amount,0),
			-- ri.ReceiptModDate  = GETDATE(), ri.ReceiptModUserId  ='EA8DA450-4564-4359-9D08-DCDB3591AD16'
			-- from Receipt ri 
			-- CROSS APPLY (
			-- 	SELECT SUM(rix.ReceiptInvoiceInvoiceAmountDocCur) allocated_amount,rx.ReceiptCode receipt_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir
			-- 	INNER JOIN Invoice i with (nolock) ON RTRIM(i.InvoiceLegalNumber) = RTRIM(issoir.invoice_legal_number) 
			-- 	INNER JOIN ReceiptInvoice rix WITH (NOLOCK) ON rix.ReceiptInvoice_InvoiceId = i.InvoiceId 
			-- 	INNER JOIN Receipt rx WITH (NOLOCK) on rx.ReceiptId = rix.ReceiptInvoice_ReceiptId
			-- 	WHERE LEFT(i.InvoiceCode,3) =@areacode and issoir.status ='X'
			-- 	GROUP BY rx.ReceiptCode
			-- ) tbl 
			-- WHERE RTRIM(ri.ReceiptCode) = tbl.receipt_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Receipt','update','',getdate())
			--select * from ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr

			-- UPDATE i
			-- SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) + ISNULL(tbl.allocated_amount,0)
			-- FROM Invoice i 
			-- CROSS APPLY (
			-- 	SELECT SUM(rix.ReceiptInvoiceInvoiceAmountDocCur) allocated_amount,i.InvoiceCode invoice_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir
			-- 	INNER JOIN Invoice i with (nolock) ON RTRIM(i.InvoiceLegalNumber) = RTRIM(issoir.invoice_legal_number) 
			-- 	INNER JOIN ReceiptInvoice rix WITH (NOLOCK) ON rix.ReceiptInvoice_InvoiceId = i.InvoiceId 
			-- 	WHERE LEFT(i.InvoiceCode,3) =@areacode and issoir.status ='X'
			-- 	GROUP BY i.InvoiceCode
			-- ) tbl
			-- where RTRIM(i.InvoiceCode)  = tbl.invoice_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','',getdate())

			DELETE FROM ReceiptInvoice 
			Where ReceiptInvoice_InvoiceId IN(
				select 
				distinct i.InvoiceId  
				from ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir
				INNER JOIN Invoice i with (nolock) ON RTRIM(i.InvoiceLegalNumber) = RTRIM(issoir.invoice_legal_number) 
				WHERE LEFT(i.InvoiceCode,3) =@areacode and issoir.status ='X'
			)
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'ReceiptInvoice','delete','',getdate())


			PRINT 'UPDATE OUTSTANDING AMOUNT'
			-- UPDATE cn 
			-- set cn.CreditNoteOutStandingAmountDocCur = ISNULL(cn.CreditNoteOutStandingAmountDocCur,0)+isnull(tbl.allocated_amount,0)
			-- from CreditNote cn 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,cn.CreditNoteCode credit_note_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir
			-- 	INNER JOIN Invoice i with (nolock) ON RTRIM(i.InvoiceLegalNumber) = RTRIM(issoir.invoice_legal_number)
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_InvoiceId = i.InvoiceId
			-- 	INNER JOIN CreditNote cn WITH (NOLOCK) on cn.CreditNoteId = cni.CreditNoteInvoice_CreditNoteId
			-- 	WHERE LEFT(i.InvoiceCode,3) =@areacode and issoir.status ='X'
			-- 	GROUP BY cn.CreditNoteCode
			-- ) tbl 
			-- WHERE RTRIM(cn.CreditNoteCode) = tbl.credit_note_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','outstanding',getdate())

			-- UPDATE i
			-- SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) + ISNULL(tbl.allocated_amount,0)
			-- FROM Invoice i 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,i.InvoiceCode invoice_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir
			-- 	INNER JOIN Invoice i with (nolock) ON RTRIM(i.InvoiceLegalNumber) = RTRIM(issoir.invoice_legal_number)
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_InvoiceId = i.InvoiceId
			-- 	WHERE LEFT(i.InvoiceCode,3) =@areacode and issoir.status ='X'
			-- 	GROUP BY i.InvoiceCode
			-- ) tbl
			-- where RTRIM(i.InvoiceCode)  = tbl.invoice_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','outstanding',getdate())
			
			PRINT 'UPDATE OUTSTANDING AMOUNT DONE'

			DELETE FROM CreditNoteInvoice
			WHERE CreditNoteInvoice_InvoiceId IN(
				SELECT DISTINCT i.InvoiceId 
				from ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw issoir
				INNER JOIN Invoice i with (nolock) ON RTRIM(i.InvoiceLegalNumber) = RTRIM(issoir.invoice_legal_number)
				WHERE LEFT(i.InvoiceCode,3) =@areacode and issoir.status ='X'
			)
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteInvoice','delete','',getdate())
		END
		
		PRINT 'UPDATE STATUS INVOICE CANCEL DONE'
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in UPDATE STATUS INVOICE CANCEL : ' + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --INSERT INTO INVOICE PRODUCT
		PRINT 'INSERT INTO INVOICE PRODUCT'
			IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_SalesOrderInvoiceRaw] soir where ISNULL(soir.invoice_code,'') ='' AND SUBSTRING(soir.invoice_legal_number,2,3)=@areacode)
			BEGIN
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
				INNER JOIN UnitOfMeasure  um ON pr.ProductConversionRule_UnitOfMeasureId = um.UnitOfMeasureId AND um.UnitOfMeasureCode = 'PACK' 
				CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
				WHERE rtrim(T.AreaCode) = @areacode AND ISNULL(sopr.invoice_code,'') = '' and t.InvoiceStatus ='C' and ISNULL(sopr.invoice_code,'') =''
				AND NOT EXISTS (
					SELECT 1 FROM InvoiceProduct ip where ip.InvoiceProduct_InvoiceId =t.InvoiceId 
					and ip.InvoiceProduct_ProductConversionRuleId =pr.ProductConversionRuleId 
				)
				AND EXISTS (
					SELECT  1 FROM Invoice i with (nolock)
					INNER JOIN SalesOrder so with (nolock) on i.Invoice_SalesOrderId = so.SalesOrderId 
					where so.SalesOrderCode  = sopr.sales_order_code and i.InvoiceCode = t.InvoiceCode
				)
				INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'InvoiceProduct','insert','',getdate())
			END
			
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [InvoiceProduct]: ' + @areacode + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --UPDATE CANCEL MOVEMENT
		PRINT 'UPDATE CANCEL MOVEMENT SO'
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw issomr WHERE issomr.movement_status ='R' and LEFT(issomr.movement_code,3)=@areacode)
		BEGIN
			UPDATE m 
			SET m.MovementStatus = issomr.movement_status,
				m.Movement_CancellationReasonId = c.CancellationReasonId,
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM 
			Movement m 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw issomr ON m.MovementCode = issomr.movement_code 
			LEFT JOIN CancellationReason c ON RTRIM(c.CancellationReasonDescription)  = issomr.cancellation_reason 
			where LEFT(issomr.movement_code,3) = @areacode AND issomr.movement_status ='R' AND m.MovementStatus <> 'R'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','update','movement canceled',getdate())
		END
		PRINT 'UPDATE CANCEL MOVEMENT SO DONE'
		
		PRINT 'UPDATE CANCEL MOVEMENT PO'
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementRaw issomr WHERE issomr.movement_status ='R' and LEFT(issomr.movement_code,3)=@areacode)
		BEGIN
			UPDATE m 
			SET m.MovementStatus = issomr.movement_status,
				m.Movement_CancellationReasonId = c.CancellationReasonId,
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM 
			Movement m 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementRaw issomr ON m.MovementCode = issomr.movement_code 
			LEFT JOIN CancellationReason c ON RTRIM(c.CancellationReasonDescription)  = issomr.cancellation_reason 
			where LEFT(issomr.movement_code,3) = @areacode AND issomr.movement_status ='R' AND m.MovementStatus <> 'R'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'movement','update','movoement reject',getdate())
		END
		PRINT 'UPDATE CANCEL MOVEMENT PO DONE'

		PRINT 'INSERT LOG MOVEMENT STATUS'
		INSERT INTO MovementStatusLog (MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate ,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
		SELECT NewID() MovementStatusLogId, m.MovementId MovementStatusLog_MovementId, 'R' MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,m.MovementDDMSiteId MovementStatusLogDDMSiteId,m.MovementDDMBatch MovementStatusLogDDMBatch
		FROM Movement m WITH (NOLOCK)
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw issomr ON m.MovementCode = issomr.movement_code 
		where issomr.movement_status ='R' AND LEFT(issomr.movement_code,3) = @areacode

		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
	END TRY
	BEGIN CATCH
    -- Custom error message for the log table insert
		set @so_err = 'Error UPDATE CANCEL MOVEMENT: ' + @areacode + ' ' + ERROR_MESSAGE();
		THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO MOVEMENT SALES ORDER
		PRINT 'INSERT INTO MOVEMENT SALES ORDER'
		IF EXISTS(select 1 from [ISMSINTDB_ID].[dbo].iSMSBV1_SalesOrderRaw issor WITH (NOLOCK) where ISNULL(issor.sales_order_code,'') = '' and RIGHT(issor.area_code,3)=@areacode)
		BEGIN
			BEGIN --INSERT INTO TempSORawMovement
			INSERT INTO #TempSORawMovement(sales_order_code,salesman_code,sales_type,customer_code,sales_point_code,area_code,price_list_code,sales_order_status,approval_status,ayo_so_code,product_code,quantity,price)
			select
				issor2.sales_order_code,
				issor.salesman_code,
				issor.sales_type,
				issor.customer_code,
				issor.sales_point_code,
				RIGHT(issor.area_code,3) area_code,
				issor.price_list_code,
				issor.sales_order_status,
				issor.approval_status,
				issor.ayo_so_code,
				issopr.product_code,
				issopr.quantity,
				issopr.net_amount price
			FROM
				ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw issor
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor2 ON
				CASE WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code END = 
				CASE WHEN ISNULL(issor.sales_order_code,'') <> '' THEN issor2.sales_order_code ELSE issor2.ayo_so_code END
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderProductRaw issopr ON
			CASE 
				WHEN ISNULL(issopr.sales_order_code,'') <> '' THEN issopr.sales_order_code ELSE issopr.ayo_so_code  
			END = 
			CASE 
				WHEN ISNULL(issopr.sales_order_code,'') <> '' THEN issor2.sales_order_code ELSE issor2.ayo_so_code 
			END
		END	

			BEGIN --INSERT INTO TempSOMovementProductList
			INSERT INTO #TempSOMovementProductList(movement_product_list_id,movement_product_list_moduserid,movement_product_list_moddate,movement_product_list_ddmsiteid,movement_product_list_ddm_batch,transaction_ayo_code,transaction_code,transaction_type,transaction_product_code,area_code)
			select newid() movement_product_list_id, t.* from (
			select
				DISTINCT 'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS movement_product_list_moduserid,
				FORMAT(getdate(),'yyyy-MM-dd HH:mm:ss') AS movement_product_list_moddate,
				ddm.SiteInfo_DDMSiteId movement_product_list_ddmsiteid,
				ddm.SiteInfoDDMBatch movement_product_list_ddm_batch,
				r.ayo_so_code transaction_ayo_code,
				r.sales_order_code transaction_code,
				'sales_order' transaction_type,
				'' transaction_product_code,
				r.area_code
			FROM
			#TempSORawMovement r 
			CROSS APPLY ( SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch	FROM dbo.SiteInfo WITH (NOLOCK)	WHERE RIGHT(SiteInfoDDMSiteDescription,	3) = @areacode) ddm
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult m WITH (NOLOCK) ON
				CASE WHEN ISNULL(r.sales_order_code,'') <> '' THEN r.sales_order_code ELSE r.ayo_so_code END =
				CASE WHEN ISNULL(r.sales_order_code,'') <> '' THEN m.transaction_code ELSE m.transaction_ayo_code END
				where r.area_code=@areacode AND m.area_code IS NULL 
			) as t
		END

			BEGIN --INSERT INTO TempSOMovementProduct
			INSERT INTO #TempSOMovementProduct (MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch,SalesOrderId,AreaCode)
			Select
				newid() MovementProductId,
				tblMovementProduct.* FROM (
					SELECT 
					DISTINCT sop.SalesOrderProduct_ProductConversionRuleId  MovementProduct_ProductConversionRuleId,
					t.movement_product_list_id MovementProduct_MovementProductListId,
					sop.SalesOrderProductQuantity MovementProductQuantity,
					t.movement_product_list_moduserid MovementProductModUserId,
					GETDATE() MovementProductModDate,
					t.movement_product_list_ddmsiteid MovementProductDDMSiteId,
					t.movement_product_list_ddm_batch MovementProductDDMBatch,
					sop.SalesOrderProduct_SalesOrderId SalesOrderId,
					t.area_code areacode
					from SalesOrderProduct sop 
					INNER JOIN  ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult issor on issor.sales_order_id = sop.SalesOrderProduct_SalesOrderId 
					INNER JOIN #TempSOMovementProductList t on
					CASE WHEN ISNULL(t.transaction_code,'') <> '' THEN t.transaction_code ELSE t.transaction_ayo_code END =
					CASE WHEN ISNULL(t.transaction_code,'') <> '' THEN issor.sales_order_code ELSE issor.ayo_so_code END 	
					WHERE t.area_code=@areacode
			) AS tblMovementProduct
		END

			BEGIN --INSERT INTO MOVEMENT
			PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult'
			INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult ([movement_product_list_id], [movement_product_list_moduserid], [movement_product_list_moddate], [movement_product_list_ddmsiteid], [movement_product_list_ddm_batch], [transaction_ayo_code], [transaction_code], [transaction_type], [transaction_product_code], [area_code])
			SELECT [movement_product_list_id], [movement_product_list_moduserid], [movement_product_list_moddate], [movement_product_list_ddmsiteid], [movement_product_list_ddm_batch], [transaction_ayo_code], [transaction_code], [transaction_type], [transaction_product_code], [area_code]
			FROM #TempSOMovementProductList where area_code=@areacode
	
			PRINT 'INSERT INTO MovementProductList'
			INSERT INTO MovementProductList (MovementProductListId,MovementProductListModUserId,MovementProductListModDate,MovementProductListDDMSiteId,MovementProductListDDMBatch)
			SELECT movement_product_list_id,movement_product_list_moduserid,movement_product_list_moddate,movement_product_list_ddmsiteid,movement_product_list_ddm_batch
			FROM #TempSOMovementProductList where area_code=@areacode
	
			INSERT INTO MovementProduct (MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch)
			SELECT DISTINCT MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch
			FROM #TempSOMovementProduct where areacode=@areacode
	
			--select * from #TempMovementProduct
	
			PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult ENDPOINT TO'
			--NEWID() MovementEndPointId
			INSERT INTO [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult(MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch,TransactionCode,TransactionType,AreaCode,MovementEndpointTarget)
			SELECT NEWID() MovementEndPointId,tbl_TempMovementProduct.* FROM (
			SELECT 
			DISTINCT
			'O' AS MovementEndPointStockStatus,'C' AS MovementEndPointType,NULL AS MovementEndPoint_BusnOperationSiteId,so.SalesOrder_CustomerId AS MovementEndPoint_CustomerId,
			NULL AS MovementEndPoint_EmployeeId,NULL AS MovementEndPoint_LocationId,NULL AS MovementEndPoint_JobFunctionId,NULL AS MovementEndPoint_PositionId,mp.MovementProduct_MovementProductListId AS MovementEndPoint_MovementProductListId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,GETDATE() AS MovementEndPointModDate,mp.MovementProductDDMSiteId AS MovementEndPointDDMSiteId,
			mp.MovementProductDDMBatch AS MovementEndPointDDMBatch, so.SalesOrderCode as TransactionCode,'sales_order' as TransactionType ,mp.areacode  as AreaCode,'to' as MovementEndpointTarget
			FROM SalesOrder so with (nolock)
			INNER JOIN  #TempSOMovementProduct mp ON so.SalesOrderId  = mp.SalesOrderId 
			LEFT JOIN MovementEndPoint e WITH (NOLOCK) on e.MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
			where e.MovementEndPoint_MovementProductListId IS NULL and mp.areacode=@areacode
			) AS tbl_TempMovementProduct 
	
			--select * from #TempMovementProduct
			--37FE08AA-A54C-4CFE-A902-8BE65C3D818E
			PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult ENDPOINT FROM'
			--select * from [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult
			INSERT INTO [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult(MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch,TransactionCode,TransactionType,AreaCode,MovementEndpointTarget)
			SELECT newid() MovementEndPointId,tbl_endpoint.* FROM (
				SELECT 
				DISTINCT 'O' AS MovementEndPointStockStatus,'B' AS MovementEndPointType,NULL AS MovementEndPoint_BusnOperationSiteId,null AS MovementEndPoint_CustomerId,
				NULL AS MovementEndPoint_EmployeeId,Location.LocationID AS MovementEndPoint_LocationId,NULL AS MovementEndPoint_JobFunctionId,NULL AS MovementEndPoint_PositionId,TRY_CAST(mp.MovementProduct_MovementProductListId AS uniqueidentifier) AS MovementEndPoint_MovementProductListId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,GETDATE() AS MovementEndPointModDate,TRY_CAST(mp.MovementProductDDMSiteId AS uniqueidentifier) AS MovementEndPointDDMSiteId,
				mp.MovementProductDDMBatch AS MovementEndPointDDMBatch,so.SalesOrderCode as TransactionCode,'sales_order' as TransactionType,mp.areacode as AreaCode,'from' as MovementEndpointTarget
				FROM SalesOrder so with (nolock)
				INNER JOIN  #TempSOMovementProduct mp ON so.SalesOrderId = mp.SalesOrderId 
				--LEFT JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult m on MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
				--LEFT JOIN MovementEndPoint e WITH (NOLOCK) on e.MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
				INNER JOIN dbo.Location ON dbo.Location.Location_BusnOperationSiteId = so.SalesOrder_BusnOperationSiteId
				INNER JOIN dbo.LocationType ON dbo.Location.Location_LocationTypeId = dbo.LocationType.LocationTypeId AND RTRIM(locationtypecode)  = 'MAIN'
				where mp.areacode=@areacode
				AND NOT EXISTS(
					SELECT 1 FROM MovementEndPoint e WITH (NOLOCK) wHERE e.MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
				)
			) as tbl_endpoint
	
			PRINT 'INSERT INTO TABLE MovementEndPoint'
			INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
			SELECT DISTINCT m.MovementEndPointId, M.MovementEndPointStockStatus, m.MovementEndPointType, m.MovementEndPoint_BusnOperationSiteId, m.MovementEndPoint_CustomerId, m.MovementEndPoint_EmployeeId,m.MovementEndPoint_LocationId, m.MovementEndPoint_JobFunctionId,m.MovementEndPoint_PositionId, m.MovementEndPoint_MovementProductListId, m.MovementEndPointModUserId, m.MovementEndPointModDate, m.MovementEndPointDDMSiteId, m.MovementEndPointDDMBatch
			FROM [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult m
			INNER JOIN SalesOrder so WITH (NOLOCK) ON so.SalesOrderCode = m.TransactionCode AND m.TransactionType='sales_order' --and m.area_code = @areacode
			INNER JOIN #TempSORawMovement r ON r.sales_order_code = so.SalesOrderCode  
			LEFT JOIN MovementEndPoint mpl ON mpl.MovementEndPoint_MovementProductListId = m.MovementEndPoint_MovementProductListId
			WHERE mpl.MovementEndPoint_MovementProductListId IS NULL and RIGHT(r.area_code,3)=@areacode
			--AND r.MovementEndPoint_MovementProductListId = m.MovementEndPoint_MovementProductListId
	 
	
			DECLARE @movement_number_master int
			DECLARE @movement_number_trans int
			SELECT @movement_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'MOVEMENT'
			SELECT @movement_number_trans=RIGHT(MAX(rtrim(m.movementcode)),7) from Movement m  WITH (ROWLOCK)
	
			IF(@movement_number_trans > @movement_number_master)
			BEGIN
				PRINT concat('UPDATE Movemetn COUNTER:',@movement_number_master,'-->',@movement_number_trans);
				UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@movement_number_trans WHERE CodeNumberCounterCode = 'MOVEMENT'
			END
			--SUB1547455
			--select CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'MOVEMENT'
			--SELECT RIGHT(MAX(RTRIM(MovementCode)),7) from Movement
			--SELECT TOP 2 * FROM Movement order by movementmoddate desc
			PRINT 'INSERT INTO SO MOVEMENT'
			
			INSERT INTO #TempMovementData(MovementId, MovementCode, MovementDescription,MovementDate, MovementReason, MovementStatus,Movement_CancellationReasonId,MovementLegalNumber, Movement_MovementTypeId,
				  MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId,Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
				  MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber,MovementTransportCompanyContractNumber,MovementFrom_JourneyId, MovementTo_JourneyId,
				 Movement_SalesOrderId, Movement_PurchaseOrderId,Movement_ReconciliationId, MovementParent_MovementId,MovementPosted, MovementPrinted,MovementModUserId, MovementModDate,
				  MovementDDMSiteId, MovementDDMBatch,MovementIsPostedToItrack, MovementIsPostedAfterCancellation)
			Select newid() MovementId, 
			CONCAT(RTRIM(RIGHT(MovementTemp.Area_Code,3)),FORMAT((rx.CodeNumberCounterCounter + 1) + (ROW_NUMBER() OVER(ORDER BY MovementTemp.MovementModDate) -1),'0000000')) MovementCode,
			'' MovementDescription, MovementTemp.MovementModDate,
			MovementTemp.MovementReason,MovementTemp.MovementStatus, MovementTemp.Movement_CancellationReasonId,MovementTemp.MovementLegalNumber,MovementTemp.Movement_MovementTypeId,
			MovementTemp.MovementFrom_MovementEndPointId,MovementTemp.MovementTo_MovementEndPointId,
			MovementTemp.MovementRedirect_MovementEndPointId,
			MovementTemp.Movement_TransportCompanyId,
			MovementTemp.MovementTransportCompanyVehiclePlateNumber,
			MovementTemp.MovementTransportCompanyDriverName,
			MovementTemp.MovementTransportCompanyLicenceNumber,
			MovementTemp.MovementTransportCompanyContractNumber,
			MovementTemp.MovementFrom_JourneyId,
			MovementTemp.MovementTo_JourneyId,
			MovementTemp.Movement_SalesOrderId,
			MovementTemp.Movement_PurchaseOrderId,
			MovementTemp.Movement_ReconciliationId,
			MovementTemp.MovementParent_MovementId,
			MovementTemp.MovementPosted,
			MovementTemp.MovementPrinted,
			MovementTemp.MovementModUserId,
			MovementTemp.MovementModDate,
			MovementTemp.MovementDDMSiteId,
			MovementTemp.MovementDDMBatch,
			MovementTemp.MovementIsPostedToItrack,
			MovementTemp.MovementIsPostedAfterCancellation
			FROM (
				SELECT 
				DISTINCT
				r.area_code area_code,
				NULL AS MovementReason,
				CASE 
					WHEN ct.CustomerTypeCode IN ('GT') THEN 'E' ELSE 'C'
				END
				AS MovementStatus,
				NULL AS Movement_CancellationReasonId,
				NULL AS MovementLegalNumber,
				--'59008C85-8AEA-46BD-9BD6-F51D53EECB60' AS Movement_MovementTypeId,
				'5480E8CE-F7FB-475A-95E7-CFA0CA387F22' AS Movement_MovementTypeId,
				mf.MovementEndPointId MovementFrom_MovementEndPointId,
				mt.MovementEndPointId MovementTo_MovementEndPointId,
				NULL AS MovementRedirect_MovementEndPointId,
				NULL AS Movement_TransportCompanyId,
				NULL AS MovementTransportCompanyVehiclePlateNumber,
				NULL AS MovementTransportCompanyDriverName,
				NULL AS MovementTransportCompanyLicenceNumber,
				NULL AS MovementTransportCompanyContractNumber,
				NULL AS MovementFrom_JourneyId,
				NULL AS MovementTo_JourneyId,
				so.SalesOrderId AS Movement_SalesOrderId,
				NULL Movement_PurchaseOrderId,
				NULL AS Movement_ReconciliationId,
				NULL AS MovementParent_MovementId,
				'0' AS MovementPosted,
				'0' AS MovementPrinted,
				'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementModUserId,
				GETDATE() AS MovementModDate,
				so.SalesOrderDDMSiteId AS MovementDDMSiteId,
				so.SalesOrderDDMBatch AS MovementDDMBatch,
				'0' AS MovementIsPostedToItrack,
				'0' AS MovementIsPostedAfterCancellation
				FROM 
				SalesOrder so WITH (NOLOCK)
				INNER JOIN #TempSORawMovement r on r.sales_order_code = so.SalesOrderCode 
				INNER JOIN Customer WITH (NOLOCK) ON Customer.CustomerCode = r.customer_code
				INNER JOIN CustomerType ct on ct.CustomerTypeId = Customer.Customer_CustomerTypeId
				--LEFT JOIN SalesType st on st.SalesTypeId = so.SalesOrder_SalesTypeId  
				INNER JOIN #TempSOMovementProductList pl on pl.transaction_code = r.sales_order_code and pl.transaction_type='sales_order'
				LEFT JOIN MovementProductList mpl WITH (NOLOCK) on mpl.MovementProductListId = pl.movement_product_list_id
				INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult mf WITH (NOLOCK) on so.SalesOrderCode  = mf.TransactionCode AND mf.TransactionType ='sales_order' AND mf.MovementEndPointTarget='from' AND mf.MovementEndPoint_MovementProductListId = pl.movement_product_list_id
				INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult mt WITH (NOLOCK) on so.SalesOrderCode  = mt.TransactionCode AND mt.TransactionType ='sales_order' AND mt.MovementEndPointTarget='to' AND mt.MovementEndPoint_MovementProductListId = pl.movement_product_list_id
				WHERE pl.area_code=@areacode
				--WHERE mpl.MovementProductListId IS NULL
			) AS MovementTemp
			CROSS APPLY (
				SELECT
				CodeNumberCounterCounter,
				CodeNumberCounterDigitCount
				FROM dbo.CodeNumberCounter c
				WITH (ROWLOCK)  where c.CodeNumberCounterCode='movement'
			) rx
		
			INSERT INTO movement (MovementId, MovementCode, MovementDescription,MovementDate, MovementReason, MovementStatus,Movement_CancellationReasonId,MovementLegalNumber, Movement_MovementTypeId,
				  MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId,Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
				  MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber,MovementTransportCompanyContractNumber,MovementFrom_JourneyId, MovementTo_JourneyId,
				 Movement_SalesOrderId, Movement_PurchaseOrderId,Movement_ReconciliationId, MovementParent_MovementId,MovementPosted, MovementPrinted,MovementModUserId, MovementModDate,
				  MovementDDMSiteId, MovementDDMBatch,MovementIsPostedToItrack, MovementIsPostedAfterCancellation)
			SELECT MovementId, MovementCode, MovementDescription,MovementDate, MovementReason, MovementStatus,Movement_CancellationReasonId,MovementLegalNumber, Movement_MovementTypeId,
				  MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId,Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
				  MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber,MovementTransportCompanyContractNumber,MovementFrom_JourneyId, MovementTo_JourneyId,
				 Movement_SalesOrderId, Movement_PurchaseOrderId,Movement_ReconciliationId, MovementParent_MovementId,MovementPosted, MovementPrinted,MovementModUserId, MovementModDate,
				  MovementDDMSiteId, MovementDDMBatch,MovementIsPostedToItrack, MovementIsPostedAfterCancellation
			FROM #TempMovementData

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','insert','movement so',getdate())

			SELECT @movement_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'MOVEMENT'
			SELECT @movement_number_trans=RIGHT(MAX(rtrim(m.movementcode)),7) from Movement m  WITH (ROWLOCK)
			IF(@movement_number_trans > @movement_number_master)
			BEGIN
				PRINT concat('UPDATE Movemetn COUNTER:',@movement_number_master,'-->',@movement_number_trans);
				UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@movement_number_trans WHERE CodeNumberCounterCode = 'MOVEMENT'
				END
			END

			PRINT 'INSERT LOG'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			SELECT NewID() MovementStatusLogId, m.MovementId MovementStatusLog_MovementId, 'C' MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,m.MovementDDMSiteId MovementStatusLogDDMSiteId,m.MovementDDMBatch MovementStatusLogDDMBatch
			FROM #TempMovementData m

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())

			TRUNCATE TABLE #TempMovementData
		END

		PRINT 'INSERT INTO MOVEMENT SALES ORDER DONE'
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT INTO MOVEMENT SALES ORDER: ' + @areacode + ' ' + ERROR_MESSAGE(); 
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
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_PaymentRaw] p where ISNULL(p.receipt_code,'') ='' AND RIGHT(p.area_code,3)=@areacode)
		BEGIN
			INSERT INTO Receipt([ReceiptId], [ReceiptCode], [ReceiptDescription], [ReceiptDate], [ReceiptState], [ReceiptAmountDocCur], [ReceiptDocument_CurrencyId], [ReceiptAmountBasCur], [ReceiptBase_CurrencyId], [ReceiptAmountSbsCur], [ReceiptSndBase_CurrencyId], [ReceiptOutstandingAmountDocCur], [Receipt_ReceiptTypeId], [Receipt_BusnOperationSiteId], [Receipt_CustomerId], [Receipt_PaymentFormId], [Receipt_CancellationReasonId], [Receipt_BankId], [Receipt_BankBranchId], [ReceiptDueDate], [ReceiptBankAccount], [ReceiptReferenceNumber], [ReceiptLegalNumber], [ReceiptPosted], [ReceiptPrinted], [Receipt_ReconciliationItemId], [ReceiptModUserId], [ReceiptModDate], [ReceiptDDMSiteId], [ReceiptDDMBatch], [ReceiptConfirmationNumber], [Receipt_VisitId], [ReceiptCashLimitApprovalCode], [ReceiptCashLimitDifference], [ReceiptCollection])
			SELECT [ReceiptId], [ReceiptCode], [ReceiptDescription], [ReceiptDate], [ReceiptState], [ReceiptAmountDocCur], [ReceiptDocument_CurrencyId], [ReceiptAmountBasCur], [ReceiptBase_CurrencyId], [ReceiptAmountSbsCur], [ReceiptSndBase_CurrencyId], [ReceiptOutstandingAmountDocCur], [Receipt_ReceiptTypeId], [Receipt_BusnOperationSiteId], [Receipt_CustomerId], [Receipt_PaymentFormId], [Receipt_CancellationReasonId], [Receipt_BankId], [Receipt_BankBranchId], [ReceiptDueDate], [ReceiptBankAccount], [ReceiptReferenceNumber], [ReceiptLegalNumber], [ReceiptPosted], [ReceiptPrinted], [Receipt_ReconciliationItemId], [ReceiptModUserId], [ReceiptModDate], [ReceiptDDMSiteId], [ReceiptDDMBatch], [ReceiptConfirmationNumber], [Receipt_VisitId], [ReceiptCashLimitApprovalCode], [ReceiptCashLimitDifference], [ReceiptCollection]
			FROM [ISMSINTDB_ID].dbo.iSMSBV1_Receipt_iSMS r with (nolock)
			--LEFT JOIN  [ISMSINTDB_ID].dbo.[iSMSBV1_PaymentResult] p on p.ayo_receipt_code = r.ayoreceiptcode
			WHERE RIGHT(r.area_code,3) = @areacode --ISNULL(p.receipt_code,'') = '' and 
			AND NOT EXISTS(
				SELECT 1 FROM [ISMSINTDB_ID].dbo.[iSMSBV1_PaymentResult] p where p.ayo_receipt_code = r.ayoreceiptcode
			)
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Payment','insert','',getdate())
		END
		
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSERT [Receipt]: ' + @areacode + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY--UPDATE COUNTER PAYMENT
		PRINT 'UPDATE CODE COUNTER PAYMENT'
		 
		SET @MaxReceiptCode = (SELECT MAX(c.ReceiptCode) 
		FROM ISMSINTDB_ID.dbo.iSMSBV1_Receipt_iSMS c 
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
		set @xx_err = 'Error in Update [Receipt]: ' + @areacode + ' ' + ERROR_MESSAGE(); 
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
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_PaymentRaw] p where ISNULL(p.receipt_code,'') ='' AND RIGHT(p.area_code,3)=@areacode)
		BEGIN
			INSERT INTO [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentResult](receipt_id,[receipt_code], [receipt_date], [receipt_type], [is_payment_collection], [payment_form_code], [receipt_legal_number], [salesman_code], [salesman_name], [confirmation_no_block_customer], [customer_code], [sales_point_code], [area_code], [receipt_due_date], [receipt_reference_number], [receipt_amount], [status], [cancellation_reason], [ayo_receipt_code], [updated_at], [csv_filename], [file_sequence])
			select r.receiptid,r.receiptcode, p.[receipt_date], p.[receipt_type], p.[is_payment_collection], p.[payment_form_code], p.[receipt_legal_number], p.[salesman_code], p.[salesman_name], p.[confirmation_no_block_customer], p.[customer_code], p.[sales_point_code], p.[area_code], p.[receipt_due_date], p.[receipt_reference_number], p.[receipt_amount], p.[status], p.[cancellation_reason], p.[ayo_receipt_code], p.[updated_at], p.[csv_filename], p.[file_sequence]
			FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentRaw] p with (nolock)
			INNER JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_Receipt_iSMS] r with (nolock) on p.ayo_receipt_code = r.ayoreceiptcode
			--LEFT JOIN [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentResult] pr with (nolock) on pr.ayo_receipt_code = r.ayoreceiptcode
			where RIGHT(r.area_code,3) = @areacode --ISNULL(pr.receipt_code,'') ='' and 
			AND NOT EXISTS(
				SELECT 1 FROM [ISMSINTDB_ID].[dbo].[iSMSBV1_PaymentResult] pr with (nolock) WHERE pr.ayo_receipt_code = r.ayoreceiptcode
			)
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_PaymentResult','insert','',getdate())
		END
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in INSER LOGGER Receipt: ' + @areacode + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --UPDATE PAYMENT STATUS CANCEL
		PRINT 'UPDATE PAYMENT STATUS CANCEL'
		IF EXISTS(select 1 from ISMSINTDB_ID.dbo.[iSMSBV1_PaymentRaw] p where p.status='X' AND RIGHT(p.area_code,3)=@areacode)
		BEGIN
			Update r 
			set r.ReceiptState= prx.status ,r.ReceiptModDate  = GETDATE(), r.ReceiptModUserId  ='EA8DA450-4564-4359-9D08-DCDB3591AD16',
			r.Receipt_CancellationReasonId = cr.CancellationReasonId 
			from Receipt r
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw prx on RTRIM(prx.receipt_legal_number) = RTRIM(r.ReceiptLegalNumber) 
			LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(prx.cancellation_reason)
			WHERE RIGHT(prx.area_code,3)=@areacode AND prx.status ='X' and r.ReceiptState <> 'X'

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Receipt','update','receipt canceled',getdate())

			-- UPDATE ri 
			-- set ri.ReceiptOutstandingAmountDocCur = ISNULL(ri.ReceiptOutstandingAmountDocCur,0)+isnull(tbl.allocated_amount,0),
			-- ri.ReceiptModDate  = GETDATE(), ri.ReceiptModUserId  ='EA8DA450-4564-4359-9D08-DCDB3591AD16'
			-- from Receipt ri 
			-- CROSS APPLY (
			-- 	SELECT SUM(rix.ReceiptInvoiceInvoiceAmountDocCur) allocated_amount,i.ReceiptCode receipt_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw issoir
			-- 	INNER JOIN Receipt i with (nolock) ON RTRIM(i.ReceiptLegalNumber) = RTRIM(issoir.receipt_legal_number) 
			-- 	INNER JOIN ReceiptInvoice rix WITH (NOLOCK) ON rix.ReceiptInvoice_ReceiptId = i.ReceiptId 
			-- 	WHERE LEFT(i.ReceiptCode ,3) =@areacode and issoir.status  ='X'
			-- 	GROUP BY i.ReceiptCode
			-- ) tbl 
			-- WHERE RTRIM(ri.ReceiptCode) = tbl.receipt_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Receipt','update','',getdate())
			--select * from ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr

			-- UPDATE i
			-- SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) + ISNULL(tbl.allocated_amount,0)
			-- FROM Invoice i 
			-- CROSS APPLY (
			-- 	SELECT SUM(rix.ReceiptInvoiceInvoiceAmountDocCur) allocated_amount,ix.InvoiceCode invoice_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw issoir
			-- 	INNER JOIN Receipt i with (nolock) ON RTRIM(i.ReceiptLegalNumber) = RTRIM(issoir.receipt_legal_number) 
			-- 	INNER JOIN ReceiptInvoice rix WITH (NOLOCK) ON rix.ReceiptInvoice_ReceiptId = i.ReceiptId 
			-- 	INNER JOIN Invoice ix with (nolock) ON ix.InvoiceId = rix.ReceiptInvoice_InvoiceId
			-- 	WHERE LEFT(i.ReceiptCode ,3) =@areacode and issoir.status  ='X'
			-- 	GROUP BY ix.InvoiceCode
			-- ) tbl
			-- where RTRIM(i.InvoiceCode)  = tbl.invoice_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','',getdate())


			DELETE FROM ReceiptInvoice 
			Where ReceiptInvoice_ReceiptId IN(
				select 
				distinct i.ReceiptId  
				from ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw issoir
				INNER JOIN Receipt i with (nolock) ON RTRIM(i.ReceiptLegalNumber) = RTRIM(issoir.receipt_legal_number) 
				WHERE LEFT(i.ReceiptCode ,3) =@areacode and issoir.status  ='X'
			)
			
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'ReceiptInvoice','delete','',getdate())
		END
		PRINT 'UPDATE PAYMENT STATUS CANCEL DONE'
	END TRY
	BEGIN CATCH
		-- Custom error message for the log table insert
		set @xx_err = 'Error in UPDATE PAYMENT STATUS CANCEL: ' + @areacode + ' ' + ERROR_MESSAGE(); 
		THROW 50000, @xx_err, 1;
	END CATCH;

	BEGIN TRY --INSERT INTO RECEIPT INVOICE
		PRINT 'INSERT INTO RECEIPT INVOICE'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw ipr)
		BEGIN
			INSERT INTO ReceiptInvoice(ReceiptInvoiceId,ReceiptInvoice_ReceiptId,ReceiptInvoice_InvoiceId,ReceiptInvoiceInvoiceAmountDocCur,ReceiptInvoiceAllocationAmountBasCur,ReceiptInvoiceAllocationAmountSbsCur,ReceiptInvoicePosted,ReceiptInvoiceModUserId,ReceiptInvoiceModDate,ReceiptInvoiceDDMSiteId,ReceiptInvoiceDDMBatch)
			SELECT NEWID() ReceiptInvoice_ReceiptId, tbl.*
			FROM (
				select 
				DISTINCT 
				w.receipt_id ReceiptInvoice_ReceiptId,
				issoir.invoice_id ReceiptInvoice_InvoiceId, 
				isipr.allocated_amount ReceiptInvoiceInvoiceAmountDocCur,
				isipr.allocated_amount ReceiptInvoiceAllocationAmountBasCur,
				0 ReceiptInvoiceAllocationAmountSbsCur,
				0 ReceiptInvoicePosted, 
				'EA8DA450-4564-4359-9D08-DCDB3591AD16' ReceiptInvoiceModUserId,
				GETDATE() ReceiptInvoiceModDate,
				ddm.SiteInfo_DDMSiteId ReceiptInvoiceDDMSiteId,
				ddm.SiteInfoDDMBatch ReceiptInvoiceDDMBatch 
				from ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw isipr
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult issoir with (nolock) on 
				CASE WHEN ISNULL(isipr.invoice_code,'') <> '' THEN isipr.invoice_code ELSE isipr.ayo_invoice_code END = 
				CASE WHEN ISNULL(isipr.invoice_code,'') <> '' THEN issoir.invoice_code ELSE issoir.ayo_invoice_code END
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PaymentResult w with (nolock) ON 
				CASE WHEN ISNULL(isipr.receipt_code,'') <> '' THEN isipr.receipt_code ELSE isipr.ayo_receipt_code END = 
				CASE WHEN ISNULL(isipr.receipt_code,'') <> '' THEN w.receipt_code ELSE w.ayo_receipt_code END
				LEFT JOIN ReceiptInvoice ri with (nolock) ON ri.ReceiptInvoice_ReceiptId = w.receipt_id AND ri.ReceiptInvoice_InvoiceId = issoir.invoice_id 
				INNER JOIN dbo.SiteInfo ddm ON RIGHT(SiteInfoDDMSiteDescription,3) = @areacode
				WHERE RIGHT(issoir.area_code,3)=@areacode  AND ri.ReceiptInvoiceId IS NULL
			) as tbl
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'ReceiptInvoice','insert','',getdate())
		END
		PRINT 'INSERT INTO RECEIPT INVOICE DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in INSERT INTO RECEIPT INVOICE: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --UPDATE PURCHASE ORDER APPROVAL STATUS A/R
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b WITH (NOLOCK) WHERE b.approval_status ='A' and b.status ='C' and RIGHT(b.area_code,3)=@areacode)
		BEGIN
			BEGIN --UPDATE PURCHASE ORDER STATUS=A
			PRINT 'UPDATE PURCHASE ORDER APPROCAL STATUS=A FROM AYO'
			
			UPDATE po 
			SET po.PurchaseOrderStatus ='E',po.PurchaseOrderModDate =GETDATE(),po.PurchaseOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			FROM PurchaseOrder po  
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on po.PurchaseOrderCode = b.purchase_order_code 
			WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='C' AND b.approval_status ='A' AND po.PurchaseOrderStatus <> 'E'
			PRINT 'UPDATE PURCHASE ORDER APPROCAL STATUS=A FROM AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrder','update','approved',getdate())

			PRINT 'UPDATE PURCHASE ORDER APPROVAL STATUS=A FROM PRINCIPLE'
			-- UPDATE po 
			-- SET po.PurchaseOrderStatus ='E',po.PurchaseOrderModDate =GETDATE(),po.PurchaseOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'  
			-- FROM PurchaseOrder po  
			-- CROSS APPLY (
				-- select DISTINCT b.purchase_order_id, issor.area_code,issor.approval_status, issor.status from 
				-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult b 
				-- INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw issor ON issor.ayo_po_code = b.ayo_po_code 
			-- ) tbl
			-- WHERE po.PurchaseOrderId =tbl.purchase_order_id  AND RIGHT(tbl.area_code,3) = @areacode and tbl.approval_status ='A'  AND po.PurchaseOrderStatus <> 'E' AND tbl.status='C'
			PRINT 'UPDATE PURCHASE ORDER APPROVAL STATUS=A FROM PRINCIPLE DONE'

			PRINT 'ADD LOG STATUS PO'
			INSERT INTO PurchaseOrderStatusLog(PurchaseOrderStatusLogId,PurchaseOrderStatusLog_PurchaseOrderId,PurchaseOrderStatusLogStatus,PurchaseOrderStatusLogModUserId,PurchaseOrderStatusLogModDate,PurchaseOrderStatusLogDDMSiteId,PurchaseOrderStatusLogDDMBatch)
			select newid() PurchaseOrderStatusLogId, t.[PurchaseOrderId] PurchaseOrderStatusLog_PurchaseOrderId,t.[PurchaseOrderStatus] PurchaseOrderStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' PurchaseOrderStatusLogModUserId,GETDATE() PurchaseOrderStatusLogModDate,
			t.PurchaseOrderDDMSiteId PurchaseOrderStatusLogDDMSiteId, t.PurchaseOrderDDMBatch PurchaseOrderStatusLogDDMBatch
			from (
				SELECT DISTINCT [PurchaseOrderId], [PurchaseOrderStatus],PurchaseOrderDDMSiteId, PurchaseOrderDDMBatch
				FROM PurchaseOrder po  WITH (NOLOCK)
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on po.PurchaseOrderCode = b.purchase_order_code 
				WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='C' AND b.approval_status ='A' 
			) AS t
			
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrderStatus','insert','',getdate())
		END

			BEGIN --UPDATE CREDIT NOTE STATUS=A
			PRINT 'UPDATE CREDIT NOTE APPROVAL STATUS=A FROM AYO'
			update cn 
			SET cn.CreditNoteStatus ='I', cn.CreditNoteModDate = GETDATE(), cn.CreditNoteModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			FROM CreditNote cn 
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId,ispor.status,ispor.approval_status,RIGHT(ispor.area_code,3) area_code 
				FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
				INNER JOIN PurchaseOrder po ON po.PurchaseOrderCode = ispor.purchase_order_code 
				--WHERE ISNULL(ispor.ayo_po_code,'') =''
			) tbl
			WHERE cn.CreditNote_PurchaseOrderId = tbl.PurchaseOrderId AND cn.CreditNoteStatus='O' AND tbl.approval_status='A' 
			AND cn.CreditNoteStatus <> 'I' and tbl.area_code = @areacode
			PRINT 'UPDATE CREDIT NOTE APPROVAL STATUS=A FROM AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','approved',getdate())

			PRINT 'ADD LOG STATUS CREDIT NOTE'
			INSERT INTO CreditNoteStatusLog(CreditNoteStatusLogId,CreditNoteStatusLog_CreditNoteId,CreditNoteStatusLogStatus,CreditNoteStatusLogModUserId,CreditNoteStatusLogModDate,CreditNoteStatusLogDDMSiteId,CreditNoteStatusLogDDMBatch)
			select newid() CreditNoteStatusLogId, t.[CreditNoteId] CreditNoteStatusLog_CreditNoteId,t.[CreditNoteStatus] CreditNoteStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' CreditNoteStatusLogModUserId,GETDATE() CreditNoteStatusLogModDate,
			t.CreditNoteDDMSiteId CreditNoteStatusLogDDMSiteId, t.CreditNoteDDMBatch CreditNoteStatusLogDDMBatch
			from (
				SELECT DISTINCT [CreditNoteId], [CreditNoteStatus],CreditNoteDDMSiteId, CreditNoteDDMBatch
				FROM CreditNote cn 
				CROSS APPLY (
					SELECT DISTINCT po.PurchaseOrderId,ispor.status,ispor.approval_status,RIGHT(ispor.area_code,3) area_code 
					FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
					INNER JOIN PurchaseOrder po ON po.PurchaseOrderCode = ispor.purchase_order_code 
					--WHERE ISNULL(ispor.ayo_po_code,'') =''
				) tbl
				WHERE cn.CreditNote_PurchaseOrderId = tbl.PurchaseOrderId AND cn.CreditNoteStatus='O' AND tbl.approval_status='A' 
				and tbl.area_code = @areacode
			) AS t
			
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteStatusLog','insert','',getdate())
			PRINT 'UPDATE INVOICE APPROCAL STATUS=A'
			-- UPDATE i 
			-- SET i.InvoiceStatus = 'I', i.InvoiceModDate =GETDATE(), i.InvoiceModUserId = '512D0796-EBB6-47A9-9C21-B58DD22E7041'
			-- FROM Invoice i 
			-- CROSS APPLY(
				-- SELECT RIGHT(pr.area_code,'') area_code,pr.approval_status,pr.status  FROM CreditNoteInvoice cni 
				-- INNER JOIN CreditNote cn ON cn.CreditNoteId = cni.CreditNoteInvoiceId 
				-- INNER JOIN Invoice i2 ON i2.InvoiceId  = cni.CreditNoteInvoiceId 
				-- INNER JOIN PurchaseOrder po on po.PurchaseOrderId  = cn.CreditNote_PurchaseOrderId 
				-- INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw pr ON pr.purchase_order_code = cn.CreditNote_PurchaseOrderId 
			-- ) tbl
			-- WHERE RIGHT(tbl.area_code,3)=@areacode AND tbl.approval_status ='A' AND i.InvoiceStatus <> 'I' AND tbl.status='C'
			PRINT 'UPDATE INVOICE APPROCAL STATUS=A DONE'
		END

			BEGIN --UPDATE MOVEMENT STATUS=A
			PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM AYO'
			UPDATE m 
			SET m.MovementStatus = 'E',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041'
			FROM Movement m 
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId,issor.approval_status,issor.status ,issor.purchase_order_code,right(issor.area_code,3) area_code  
				FROM PurchaseOrder po  
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw issor ON issor.purchase_order_code = po.PurchaseOrderCode 
			) tbl
			WHERE m.Movement_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.approval_status= 'A' AND tbl.status='C' 
			AND tbl.area_code=@areacode AND m.MovementStatus <> 'E'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','insert','',getdate())
		    PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM AYO DONE'

			PRINT 'ADD LOG STATUS MOVEMENT'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			select newid() MovementStatusLogId, t.[MovementId] MovementStatusLog_MovementId,t.[MovementStatus] MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,
			t.MovementDDMSiteId MovementStatusLogDDMSiteId, t.MovementDDMBatch MovementStatusLogDDMBatch
			from (
				SELECT DISTINCT [MovementId], [MovementStatus],MovementDDMSiteId, MovementDDMBatch
				FROM Movement m with (nolock)
				CROSS APPLY (
					SELECT DISTINCT po.PurchaseOrderId,issor.approval_status,issor.status ,issor.purchase_order_code,right(issor.area_code,3) area_code  
					FROM PurchaseOrder po  
					INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw issor ON issor.purchase_order_code = po.PurchaseOrderCode 
				) tbl
				WHERE m.Movement_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.approval_status= 'A' AND tbl.status='C' 
				AND tbl.area_code=@areacode
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
		   PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM PRINCIPLE'
			-- update cn 
			-- SET cn.CreditNoteStatus ='I', cn.CreditNoteModDate = GETDATE(), cn.CreditNoteModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041' 
			-- FROM CreditNote cn 
			-- CROSS APPLY (
				-- SELECT DISTINCT po.PurchaseOrderId,ispor.status,ispor.approval_status,RIGHT(ispor.area_code,3) area_code 
				-- FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
				-- INNER JOIN PurchaseOrder po ON po.PurchaseOrderCode = ispor.purchase_order_code 
				-- WHERE ISNULL(ispor.ayo_po_code,'') <> ''
			-- ) tbl
			-- WHERE cn.CreditNote_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.status='C' AND tbl.approval_status='A' AND cn.CreditNoteStatus <> 'I' and tbl.area_code = @areacode
			PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM PRINCIPLE DONE'
		END 

		END
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b WITH (NOLOCK) WHERE b.approval_status ='R' and b.status ='C' and RIGHT(b.area_code,3)=@areacode)
		BEGIN
			BEGIN --UPDATE PURCHASE ORDER STATUS=R
			PRINT 'UPDATE PURCHASE ORDER APPROCAL STATUS=R FROM AYO'
			UPDATE po 
			SET po.PurchaseOrderStatus = 'X',po.PurchaseOrderModDate =GETDATE(),po.PurchaseOrderModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
			po.PurchaseOrder_CancellationReasonId ='AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			FROM PurchaseOrder po  
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on po.PurchaseOrderCode = b.purchase_order_code 
			WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='C' AND b.approval_status ='R' AND po.PurchaseOrderStatus <> 'X'
			PRINT 'UPDATE PURCHASE ORDER APPROCAL STATUS=A FROM AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrder','update','approval reject',getdate())

			PRINT 'ADD LOG STATUS PO'
			INSERT INTO PurchaseOrderStatusLog(PurchaseOrderStatusLogId,PurchaseOrderStatusLog_PurchaseOrderId,PurchaseOrderStatusLogStatus,PurchaseOrderStatusLogModUserId,PurchaseOrderStatusLogModDate,PurchaseOrderStatusLogDDMSiteId,PurchaseOrderStatusLogDDMBatch)
			select newid() PurchaseOrderStatusLogId, t.[PurchaseOrderId] PurchaseOrderStatusLog_PurchaseOrderId,t.[PurchaseOrderStatus] PurchaseOrderStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' PurchaseOrderStatusLogModUserId,GETDATE() PurchaseOrderStatusLogModDate,
			t.PurchaseOrderDDMSiteId PurchaseOrderStatusLogDDMSiteId, t.PurchaseOrderDDMBatch PurchaseOrderStatusLogDDMBatch
			from (
				SELECT DISTINCT [PurchaseOrderId], [PurchaseOrderStatus],PurchaseOrderDDMSiteId, PurchaseOrderDDMBatch
				FROM PurchaseOrder po WITH (NOLOCK)
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on po.PurchaseOrderCode = b.purchase_order_code 
				WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='C' AND b.approval_status ='R'
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'ReceiptInvoice','insert','',getdate())
		END

		BEGIN --UPDATE CREDIT NOTE STATUS=R
			PRINT 'UPDATE CREDIT NOTE APPROVAL STATUS=R FROM AYO'
			update cn 
			SET cn.CreditNoteStatus ='X', cn.CreditNoteModDate = GETDATE(), cn.CreditNoteModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
			cn.CreditNote_CancellationReasonId ='AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			FROM CreditNote cn 
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId,ispor.status,ispor.approval_status,RIGHT(ispor.area_code,3) area_code 
				FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
				INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode = ispor.purchase_order_code 
			) tbl
			WHERE cn.CreditNote_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.status='C' AND tbl.approval_status='R' 
			AND cn.CreditNoteStatus <> 'X' and tbl.area_code = @areacode
			PRINT 'UPDATE CREDIT NOTE APPROVAL STATUS=A FROM AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','reject',getdate())

			PRINT 'UPDATE OUTSTANDING AMOUNT'
			-- UPDATE cn 
			-- set cn.CreditNoteOutStandingAmountDocCur = ISNULL(cn.CreditNoteOutStandingAmountDocCur,0)+isnull(tbl.allocated_amount,0)
			-- from CreditNote cn 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,cn.CreditNoteCode credit_note_code
			-- 	FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
			-- 	INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode = ispor.purchase_order_code 
			-- 	INNER JOIN CreditNote cn WITH (NOLOCK) on cn.CreditNote_PurchaseOrderId = po.PurchaseOrderId
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_CreditNoteId = cn.CreditNoteId
			-- 	WHERE ispor.status='C' AND ispor.approval_status='R' AND cn.CreditNoteStatus = 'X' and ispor.area_code = @areacode
			-- 	GROUP BY cn.CreditNoteCode
			-- ) tbl 
			-- WHERE RTRIM(cn.CreditNoteCode) = tbl.credit_note_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','outstanding',getdate())

			-- UPDATE i
			-- SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) + ISNULL(tbl.allocated_amount,0)
			-- FROM Invoice i 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,ix.InvoiceCode invoice_code
			-- 	FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
			-- 	INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode = ispor.purchase_order_code 
			-- 	INNER JOIN CreditNote cn WITH (NOLOCK) on cn.CreditNote_PurchaseOrderId = po.PurchaseOrderId
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_CreditNoteId = cn.CreditNoteId
			-- 	INNER JOIN Invoice ix WITH (NOLOCK) ON ix.InvoiceId = cni.CreditNoteInvoice_InvoiceId
			-- 	WHERE ispor.status='C' AND ispor.approval_status='R' AND cn.CreditNoteStatus = 'X' and ispor.area_code = @areacode
			-- 	GROUP BY ix.InvoiceCode
			-- ) tbl
			-- where RTRIM(i.InvoiceCode)  = tbl.invoice_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','outstanding',getdate())
			
			PRINT 'UPDATE OUTSTANDING AMOUNT DONE'

			DELETE FROM CreditNoteInvoice
			WHERE CreditNoteInvoice_CreditNoteId  IN(
				SELECT DISTINCT cn.CreditNoteId  
				FROM CreditNote cn WITH (NOLOCK)
				CROSS APPLY (
					SELECT DISTINCT po.PurchaseOrderId,ispor.status,ispor.approval_status,RIGHT(ispor.area_code,3) area_code 
					FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
					INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode = ispor.purchase_order_code 
				) tbl
				WHERE cn.CreditNote_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.status='C' AND tbl.approval_status='R' 
				AND cn.CreditNoteStatus = 'X' and tbl.area_code = @areacode
			)

			PRINT 'ADD LOG STATUS CN'
			INSERT INTO CreditNoteStatusLog(CreditNoteStatusLogId,CreditNoteStatusLog_CreditNoteId,CreditNoteStatusLogStatus,CreditNoteStatusLogModUserId,CreditNoteStatusLogModDate,CreditNoteStatusLogDDMSiteId,CreditNoteStatusLogDDMBatch)
			select newid() CreditNoteStatusLogId, t.[CreditNoteId] CreditNoteStatusLog_CreditNoteId,t.[CreditNoteStatus] CreditNoteStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' CreditNoteStatusLogModUserId,GETDATE() CreditNoteStatusLogModDate,
			t.CreditNoteDDMSiteId CreditNoteStatusLogDDMSiteId, t.CreditNoteDDMBatch CreditNoteStatusLogDDMBatch
			from (
				SELECT DISTINCT [CreditNoteId], [CreditNoteStatus],CreditNoteDDMSiteId, CreditNoteDDMBatch
				FROM CreditNote cnx
				CROSS APPLY (
					SELECT DISTINCT po.PurchaseOrderId,ispor.status,ispor.approval_status,RIGHT(ispor.area_code,3) area_code 
					FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderRaw ispor 
					INNER JOIN PurchaseOrder po ON po.PurchaseOrderCode = ispor.purchase_order_code 
				) tbl
				WHERE cnx.CreditNote_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.status='C' AND tbl.approval_status='R' 
				and tbl.area_code = @areacode
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteStatusLog','insert','',getdate())
		END

			BEGIN --UPDATE MOVEMENT STATUS=R
		   PRINT 'UPDATE MOVEMENT STATUS APPROVAL=R FROM AYO'
		   UPDATE m 
			SET m.MovementStatus = 'R',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
				m.Movement_CancellationReasonId ='AE97E83B-5510-4EE8-B9EF-3249890EBF35'
			FROM Movement m 
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId,issor.approval_status,issor.status ,issor.purchase_order_code,right(issor.area_code,3) area_code  
				FROM PurchaseOrder po  
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw issor ON issor.purchase_order_code = po.PurchaseOrderCode 
			) tbl
			WHERE m.Movement_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.approval_status= 'R' 
			AND tbl.status='C' AND tbl.area_code=@areacode AND m.MovementStatus <> 'R'
		   PRINT 'UPDATE MOVEMENT STATUS APPROVAL=A FROM PRINCIPLE DONE'
		   INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','update','',getdate())

		   PRINT 'ADD LOG STATUS MOVEMENT'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			select newid() MovementStatusLogId, t.[MovementId] MovementStatusLog_MovementId,t.[MovementStatus] MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,
			t.MovementDDMSiteId MovementStatusLogDDMSiteId, t.MovementDDMBatch MovementStatusLogDDMBatch
			from (
				SELECT DISTINCT m.[MovementId], m.[MovementStatus],m.MovementDDMSiteId, m.MovementDDMBatch
				FROM Movement m 
				CROSS APPLY (
					SELECT DISTINCT po.PurchaseOrderId,issor.approval_status,issor.status ,issor.purchase_order_code,right(issor.area_code,3) area_code  
					FROM PurchaseOrder po  
					INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw issor ON issor.purchase_order_code = po.PurchaseOrderCode 
				) tbl
				WHERE m.Movement_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.approval_status= 'R' 
				AND tbl.status='C' AND tbl.area_code=@areacode
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
		END
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in UPDATE APPROVAL STATUS A/R: ' + @areacode + ' '+ ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --CALL SP sp_iSMSBV1_PurchaseOrderTemp
		PRINT 'CALL SP sp_iSMSBV1_PurchaseOrderTemp'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_PurchaseOrderTemp] @Environment=@env
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_PurchaseOrder_iSMS','insert','',getdate())
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP sp_iSMSBV1_PurchaseOrderTemp: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY -- NO 2: INSERT INTO PURCHASE ORDER
		PRINT 'INSERT INTO PURCHASE ORDER'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WHERE ISNULL(a.purchase_order_code,'') ='' AND RIGHT(a.area_code,3)=@areacode)
		BEGIN
			INSERT INTO PurchaseOrder([PurchaseOrderId], [PurchaseOrderCode], [PurchaseOrderOrderDate], [PurchaseOrderReferenceNumber], [PurchaseOrderDeliveryType], [PurchaseOrderDeliveryDate], [PurchaseOrder_PurchaseTypeId], [PurchaseOrderOrder_CustomerId], [PurchaseOrderDelivery_CustomerId], [PurchaseOredrBilling_CustomerId], [PurchaseOrderPaying_CustomerId], [PurchaseOrder_BusinessOperationSiteId], [PurchaseOrder_MovementTypeId], [PurchaseOrder_CancellationReasonId], [PurchaseOrder_ReasonId], [PurchaseOrderDiscountFor], [PurchaseOrderPriceListFor], [PurchaseOrderDocumentCurrencyForm], [PurchaseOrderLicenseForm], [PurchaseOrderBlockCustomerFrom], [PurchaseOrderCreditLimitFrom], [PurchaseOrderAllPriceCategory], [PurchaseOrderOriginal_CurrencyId], [PurchaseOrderDocument_CurrencyId], [PurchaseOrderBase_CurrencyId], [PurchaseOrderSndBase_CurrencyId], [PurchaseOrder_PriceListId], [PurchaseOrderNetAmountDocCur], [PurchaseOrderNetAmountBasCur], [PurchaseOrderNetAmountSbsCur], [PurchaseOrder_ContactId], [PurchaseOrder_VisitId], [PurchaseOrderStatus], [PurchaseOrderModUserId], [PurchaseOrderModDate], [PurchaseOrderDDMSiteId], [PurchaseOrderDDMBatch], [PurchaseOrderDSDRevision])
			SELECT DISTINCT [PurchaseOrderId], [PurchaseOrderCode], [PurchaseOrderOrderDate], [PurchaseOrderReferenceNumber], [PurchaseOrderDeliveryType], [PurchaseOrderDeliveryDate], [PurchaseOrder_PurchaseTypeId], [PurchaseOrderOrder_CustomerId], [PurchaseOrderDelivery_CustomerId], [PurchaseOredrBilling_CustomerId], [PurchaseOrderPaying_CustomerId], [PurchaseOrder_BusinessOperationSiteId], [PurchaseOrder_MovementTypeId], [PurchaseOrder_CancellationReasonId], [PurchaseOrder_ReasonId], [PurchaseOrderDiscountFor], [PurchaseOrderPriceListFor], [PurchaseOrderDocumentCurrencyForm], [PurchaseOrderLicenseForm], [PurchaseOrderBlockCustomerFrom], [PurchaseOrderCreditLimitFrom], [PurchaseOrderAllPriceCategory], [PurchaseOrderOriginal_CurrencyId], [PurchaseOrderDocument_CurrencyId], [PurchaseOrderBase_CurrencyId], [PurchaseOrderSndBase_CurrencyId], [PurchaseOrder_PriceListId], [PurchaseOrderNetAmountDocCur], [PurchaseOrderNetAmountBasCur], [PurchaseOrderNetAmountSbsCur], [PurchaseOrder_ContactId], [PurchaseOrder_VisitId], [PurchaseOrderStatus], [PurchaseOrderModUserId], [PurchaseOrderModDate], [PurchaseOrderDDMSiteId], [PurchaseOrderDDMBatch], [PurchaseOrderDSDRevision]
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WITH (NOLOCK)
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult b WITH (NOLOCK) on a.ayo_po_code = b.ayo_po_code
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS c WITH (NOLOCK) on c.AyoPOCode = a.ayo_po_code
			WHERE ISNULL(a.purchase_order_code,'') = '' AND ISNULL(b.purchase_order_code,'') = '' 
			AND RIGHT(a.area_code,3)= @areacode AND a.status IN ('C','E')
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrder','insert','',getdate())
		END
		PRINT 'INSERT INTO PURCHASE ORDER DONE'

		INSERT INTO PurchaseOrderStatusLog(PurchaseOrderStatusLogId,PurchaseOrderStatusLog_PurchaseOrderId,PurchaseOrderStatusLogStatus,PurchaseOrderStatusLogModUserId,PurchaseOrderStatusLogModDate,PurchaseOrderStatusLogDDMSiteId,PurchaseOrderStatusLogDDMBatch)
		select newid() PurchaseOrderStatusLogId, t.[PurchaseOrderId] PurchaseOrderStatusLog_PurchaseOrderId,t.[PurchaseOrderStatus] PurchaseOrderStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' PurchaseOrderStatusLogModUserId,GETDATE() PurchaseOrderStatusLogModDate,
		t.PurchaseOrderDDMSiteId PurchaseOrderStatusLogDDMSiteId, t.PurchaseOrderDDMBatch PurchaseOrderStatusLogDDMBatch
		from (
			SELECT DISTINCT [PurchaseOrderId], [PurchaseOrderStatus],PurchaseOrderDDMSiteId, PurchaseOrderDDMBatch
			FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WITH (NOLOCK)
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult b WITH (NOLOCK) on a.ayo_po_code = b.ayo_po_code
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS c WITH (NOLOCK) on c.AyoPOCode = a.ayo_po_code
			WHERE ISNULL(a.purchase_order_code,'') = '' AND ISNULL(b.purchase_order_code,'') = '' 
			AND RIGHT(a.area_code,3)= @areacode AND a.status IN ('C','E')
		) AS t
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrderStatusLog','insert','',getdate())
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err  = 'Error in logic insert into purchase order: ' + @areacode + ' ' + ERROR_MESSAGE();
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
        set @so_err = 'Error in Counter PO: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --Insert Log Trans PO
		PRINT 'Insert Log Trans PO'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WITH (NOLOCK) WHERE ISNULL(a.purchase_order_code,'') ='' AND RIGHT(a.area_code,3)=@areacode)
		BEGIN
			INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult([purchase_order_id], [purchase_order_code], [salesman_code], [salesman_name], [bppb_number], [purchase_type], [customer_code], [sales_point_code], [area_code], [purchase_order_date], [pickup_date], [price_list_code], [status], [cancellation_reason], [approval_status], [ayo_po_code], [updated_at], [csv_filename], [file_sequence])
			SELECT c.[purchaseorderid], c.[purchaseordercode], a.[salesman_code], a.[salesman_name], a.[bppb_number], a.[purchase_type], a.[customer_code], a.[sales_point_code], a.[area_code], a.[purchase_order_date], a.[pickup_date], a.[price_list_code], a.[status], a.[cancellation_reason], a.[approval_status], a.[ayo_po_code], a.[updated_at], a.[csv_filename], a.[file_sequence]
			FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw a
			--LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult b WITH (NOLOCK) on a.ayo_po_code = b.ayo_po_code
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS c WITH (NOLOCK) on c.AyoPOCode = a.ayo_po_code
			WHERE ISNULL(c.PurchaseOrderCode,'') <> '' AND RIGHT(a.area_code,3) = @areacode and a.status IN ('C','E') --ISNULL(b.ayo_po_code,'') = '' AND 
			AND NOT EXISTS(
				SELECT 1 FROM  ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult b WITH (NOLOCK) WHERE a.ayo_po_code = b.ayo_po_code 
			)
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_PurchaseOrderResult','insert','',getdate())
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Insert Log Trans PO: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --UPDATE PO STATUS CANCEL
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WITH (NOLOCK) WHERE a.status='X' AND RIGHT(a.area_code,3)=@areacode)
		BEGIN
			BEGIN --UPDATE PO STATUS CANCEL
			PRINT 'UPDATE SO CANCEL AYO'
			
			UPDATE po
			SET po.PurchaseOrderStatus = b.status, po.PurchaseOrderModDate =GETDATE(),po.PurchaseOrderModUserId ='EA8DA450-4564-4359-9D08-DCDB3591AD16',
			po.PurchaseOrder_CancellationReasonId  = cr.CancellationReasonId
			FROM PurchaseOrder po
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on po.PurchaseOrderCode  = b.purchase_order_code  
			LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='X' AND po.PurchaseOrderStatus <> 'X'
			PRINT 'UPDATE SO CANCEL AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrder','update','canceled',getdate())

			PRINT 'UPDATE STATUS PO LOG'
			INSERT INTO PurchaseOrderStatusLog(PurchaseOrderStatusLogId,PurchaseOrderStatusLog_PurchaseOrderId,PurchaseOrderStatusLogStatus,PurchaseOrderStatusLogModUserId,PurchaseOrderStatusLogModDate,PurchaseOrderStatusLogDDMSiteId,PurchaseOrderStatusLogDDMBatch)
			select newid() PurchaseOrderStatusLogId, t.[PurchaseOrderId] PurchaseOrderStatusLog_PurchaseOrderId,t.[PurchaseOrderStatus] PurchaseOrderStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' PurchaseOrderStatusLogModUserId,GETDATE() PurchaseOrderStatusLogModDate,
			t.[PurchaseOrderDDMSiteId] PurchaseOrderStatusLogDDMSiteId, t.[PurchaseOrderDDMBatch] PurchaseOrderStatusLogDDMBatch
			from (
				SELECT DISTINCT po.[PurchaseOrderId], po.[PurchaseOrderStatus],po.PurchaseOrderDDMSiteId, po.PurchaseOrderDDMBatch
				FROM PurchaseOrder po WITH (NOLOCK)
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on po.PurchaseOrderCode  = b.purchase_order_code  
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
				WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='X'
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrderStatusLog','insert','',getdate())

			PRINT 'UPDATE SO CANCEL PRINCIPLE'
			UPDATE po
			SET po.PurchaseOrderStatus = b.status, po.PurchaseOrderModDate =GETDATE(),po.PurchaseOrderModUserId ='EA8DA450-4564-4359-9D08-DCDB3591AD16',
			po.PurchaseOrder_CancellationReasonId  = cr.CancellationReasonId
			FROM PurchaseOrder po
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult a on a.purchase_order_id = po.PurchaseOrderId  
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on b.ayo_po_code  = a.ayo_po_code  
			LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='X' AND po.PurchaseOrderStatus  <> 'X' 
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrder','update','principal cancel',getdate())
			PRINT 'UPDATE SO CANCEL PRINCIPLE DONE'

			PRINT 'UPDATE STATUS PO LOG'
			INSERT INTO PurchaseOrderStatusLog(PurchaseOrderStatusLogId,PurchaseOrderStatusLog_PurchaseOrderId,PurchaseOrderStatusLogStatus,PurchaseOrderStatusLogModUserId,PurchaseOrderStatusLogModDate,PurchaseOrderStatusLogDDMSiteId,PurchaseOrderStatusLogDDMBatch)
			select newid() PurchaseOrderStatusLogId, t.[PurchaseOrderId] PurchaseOrderStatusLog_PurchaseOrderId,t.[PurchaseOrderStatus] PurchaseOrderStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' PurchaseOrderStatusLogModUserId,GETDATE() PurchaseOrderStatusLogModDate,
			t.[PurchaseOrderDDMSiteId] PurchaseOrderStatusLogDDMSiteId, t.[PurchaseOrderDDMBatch] PurchaseOrderStatusLogDDMBatch
			from (
				SELECT DISTINCT po.[PurchaseOrderId], po.[PurchaseOrderStatus],po.PurchaseOrderDDMSiteId, po.PurchaseOrderDDMBatch
				FROM PurchaseOrder po WITH (NOLOCK)
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult a on a.purchase_order_id = po.PurchaseOrderId  
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b on b.ayo_po_code  = a.ayo_po_code  
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
				WHERE RIGHT(b.area_code,3) = @areacode AND b.status ='X'
			) AS t
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrderStatusLog','insert','',getdate())
		END
			BEGIN --UPDATE MOVEMENT CANCEL
			PRINT 'UPDATE MOVEMENT CANCEL AYO'
			UPDATE m 
			SET m.MovementStatus = 'R',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
				m.Movement_CancellationReasonId = tbl.CancellationReasonId
			FROM 
			Movement m 
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId,b.purchase_order_code,b.approval_status,b.status ,cr.CancellationReasonId, RIGHT(b.area_code,3) area_code 
				FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b  
				INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode  = b.purchase_order_code  
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			) tbl
			WHERE m.Movement_PurchaseOrderId  = tbl.PurchaseOrderId AND tbl.status='X' AND 
			LEFT(tbl.purchase_order_code,3) = @areacode AND m.MovementStatus <> 'R'
			PRINT 'UPDATE MOVEMENT CANCEL AYO DONE'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','update','movement canceled',getdate())

			PRINT 'INSERT STATUS LOG MOVEMENT'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			SELECT NEWID() MovementStatusLogId,m.MovementId MovementStatusLog_MovementId,'R' MovementStatusLogStatus,'512D0796-EBB6-47A9-9C21-B58DD22E7041' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,m.MovementDDMSiteId MovementStatusLogDDMSiteId,m.MovementDDMBatch MovementStatusLogDDMBatch
			FROM Movement m WITH (NOLOCK)
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId,b.purchase_order_code,b.approval_status,b.status ,cr.CancellationReasonId, RIGHT(b.area_code,3) area_code 
				FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b  
				INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode  = b.purchase_order_code  
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			) tbl
			WHERE m.Movement_PurchaseOrderId  = tbl.PurchaseOrderId AND tbl.status='X' AND 
			LEFT(tbl.purchase_order_code,3) = @areacode 
			
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
			PRINT 'UPDATE MOVEMENT CANCEL PRINCIPAL'
			UPDATE m 
			SET m.MovementStatus = 'R',
				m.MovementModDate = GETDATE(), 
				m.MovementModUserId ='512D0796-EBB6-47A9-9C21-B58DD22E7041',
				m.Movement_CancellationReasonId = tbl.CancellationReasonId
			FROM 
			Movement m 
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId ,b.purchase_order_code,b.approval_status,b.status ,cr.CancellationReasonId, RIGHT(b.area_code,3) area_code 
				FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b  
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult issor ON issor.ayo_po_code = b.ayo_po_code  
				INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode = b.purchase_order_code  
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			) tbl
			WHERE m.Movement_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.status='X' AND 
			LEFT(tbl.purchase_order_code,3) = @areacode AND m.MovementStatus <> 'R'
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movevement','update','',getdate())
			PRINT 'UPDATE MOVEMENT CANCEL PRINCIPAL DONE'

			PRINT 'INSERT STATUS LOG MOVEMENT'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			SELECT NEWID() MovementStatusLogId,m.MovementId MovementStatusLog_MovementId,'R' MovementStatusLogStatus,'512D0796-EBB6-47A9-9C21-B58DD22E7041' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,m.MovementDDMSiteId MovementStatusLogDDMSiteId,m.MovementDDMBatch MovementStatusLogDDMBatch
			FROM Movement m WITH (NOLOCK)
			CROSS APPLY (
				SELECT DISTINCT po.PurchaseOrderId ,b.purchase_order_code,b.approval_status,b.status ,cr.CancellationReasonId, RIGHT(b.area_code,3) area_code 
				FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw b  
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult issor ON issor.ayo_po_code = b.ayo_po_code  
				INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode = b.purchase_order_code  
				LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(b.cancellation_reason)
			) tbl
			WHERE m.Movement_PurchaseOrderId = tbl.PurchaseOrderId AND tbl.status='X' AND 
			LEFT(tbl.purchase_order_code,3) = @areacode

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
		END
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in UPDATE PO STATUS CANCEL DONE: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --Insert PO PRODUCT
		PRINT 'Insert PO PRODUCT'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WITH (NOLOCK) WHERE ISNULL(a.purchase_order_code,'') ='' AND a.status <> 'X'  AND RIGHT(a.area_code,3)=@areacode)
		BEGIN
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
			ispopr.price AS PurchaseOrderProductGrossAmountOrgCur,
			ispopr.price AS PurchaseOrderProductGrossAmountDocCur,
			ispopr.price AS PurchaseOrderProductGrossAmountBasCur,
			ispopr.price AS PurchaseOrderProductGrossAmountSbsCur,
			ispopr.price AS PurchaseOrderProductNetAmountOrgCur,
			ispopr.price AS PurchaseOrderProductNetAmountDocCur,
			ispopr.price AS PurchaseOrderProductNetAmountBasCur,
			ispopr.price AS PurchaseOrderProductNetAmountSbsCur,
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
			--LEFT JOIN PurchaseOrderProduct pop on pop.PurchaseOrderProduct_PurchaseOrderId = po_isms.PurchaseOrderId 
			INNER JOIN Product p with (nolock) on p.productcode = ispopr.product_code 
			INNER JOIN ProductConversionRule pr with (nolock) ON p.ProductId = pr.ProductConversionRule_ProductId 
			INNER JOIN UnitOfMeasure UOM with (nolock) ON pr.ProductConversionRule_UnitOfMeasureId = UOM.UnitOfMeasureId AND UnitOfMeasureCode = 'PACK'
			LEFT JOIN PriceListProduct pp with (nolock) ON pr.ProductConversionRuleId = pp.PriceListProduct_ProductConversionRuleId AND pp.PriceListProduct_PriceListId = po_isms.PurchaseOrder_PriceListId 
			WHERE RIGHT(ispor.area_code,3) = @areacode AND ISNULL(ispopr.purchase_order_code,'') ='' and ispor2.status IN ('C','E')
			
			-- UPDATE  po
			-- SET po.PurchaseOrderNetAmountDocCur = pod.PriceItem,
			-- po.PurchaseOrderNetAmountBasCur=pod.PriceItem,
			-- po.PurchaseOrderNetAmountSbsCur =pod.PriceItem
			-- --SELECT po.PurchaseOrderCode, pod.PurchaseOrderNetAmountDocCur 
			-- FROM PurchaseOrder po WITH (NOLOCK)
			-- INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_PurchaseOrderResult por on po.purchaseorderid = por.purchase_order_id
			-- INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_PurchaseOrderRaw ispor ON 
			-- CASE  
			-- 	WHEN ISNULL(ispor.purchase_order_code,'') <> '' THEN ispor.purchase_order_code ELSE ispor.ayo_po_code
			-- END  = 
			-- CASE 
			-- 	WHEN ISNULL(ispor.purchase_order_code,'') <> '' THEN por.purchase_order_code ELSE por.ayo_po_code
			-- END 
			-- CROSS APPLY(
			-- 	SELECT 
			-- 	SUM(pr.price) PriceItem 
			-- 	FROM [ISMSINTDB_ID].dbo.iSMSBV1_PurchaseOrderProductRaw pr
			-- 	INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_PurchaseOrderRaw y on y.ayo_po_code= pr.ayo_po_code
			-- 	WHERE  pr.ayo_po_code = ispor.ayo_po_code
			-- ) pod
			-- WHERE RIGHT(ispor.area_code,3) = @areacode
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'PurchaseOrderProduct','insert','',getdate())
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Insert PO PRODUCT: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO PO MOVEMENT
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.[iSMSBV1_PurchaseOrderRaw] a WITH (NOLOCK) WHERE ISNULL(a.purchase_order_code,'') ='' AND a.status <> 'X'  AND RIGHT(a.area_code,3)=@areacode)
		BEGIN
			BEGIN -- INSERT INTO TEMP RAW MOVEMENT
			INSERT INTO
			#TempRawMovement (purchase_order_code,salesman_code,purchase_type,customer_code,sales_point_code,area_code,	price_list_code,status,	approval_status,ayo_po_code,product_code,quantity,price)
		SELECT
		    distinct
			ispor2.purchase_order_code,
			ispor.salesman_code,
			ispor.purchase_type,
			ispor.customer_code,
			ispor.sales_point_code,
			RIGHT(ispor.area_code,3) area_code,
			ispor.price_list_code,
			ispor.status,
			ispor.approval_status,
			ispor.ayo_po_code,
			ispopr.product_code,
			ispopr.quantity,
			ispopr.price
		FROM
			ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw ispor
		left JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult ispor2 on
			CASE
				WHEN ISNULL(ispor.purchase_order_code,'') <> '' THEN ispor.purchase_order_code ELSE ispor.ayo_po_code
			END = CASE
				WHEN ISNULL(ispor.purchase_order_code,'') <> '' THEN ispor2.purchase_order_code ELSE ispor2.ayo_po_code
			END
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderProductRaw ispopr on
			CASE
				WHEN ISNULL(ispor.purchase_order_code,'') <> '' THEN ispor.purchase_order_code	ELSE ispor.ayo_po_code
			END = CASE
				WHEN ISNULL(ispor.purchase_order_code,'') <> '' THEN ispopr.purchase_order_code ELSE ispopr.ayo_po_code
			END
		WHERE
			RIGHT(ispor.area_code,3) = @areacode
		END
			BEGIN -- INSER INTO TEMP MovementProductList
			INSERT INTO #TempMovementProductList(movement_product_list_id,movement_product_list_moduserid,movement_product_list_moddate,movement_product_list_ddmsiteid,movement_product_list_ddm_batch,transaction_ayo_code,transaction_code,transaction_type,transaction_product_code,area_code)
			select newid() movement_product_list_id, t.* from
				(
				select
					DISTINCT 'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS movement_product_list_moduserid,
					getdate() AS movement_product_list_moddate,
					ddm.SiteInfo_DDMSiteId movement_product_list_ddmsiteid,
					ddm.SiteInfoDDMBatch movement_product_list_ddm_batch,
					r.ayo_po_code transaction_ayo_code,
					r.purchase_order_code transaction_code,
					'purchase_order' transaction_type,
					'' transaction_product_code,
					r.area_code
				FROM
					#TempRawMovement r 
					CROSS APPLY ( SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch	FROM dbo.SiteInfo WITH (NOLOCK)	WHERE RIGHT(SiteInfoDDMSiteDescription,	3) = @areacode) ddm
			LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult m WITH (NOLOCK) ON
				CASE
					WHEN ISNULL(r.purchase_order_code,'') <> '' THEN r.purchase_order_code ELSE r.ayo_po_code
				END =
				CASE
					WHEN ISNULL(r.purchase_order_code,'') <> '' THEN m.transaction_code ELSE m.transaction_ayo_code
				END
				where r.area_code=@areacode AND m.area_code IS NULL 
  			) as t
		END
			BEGIN --INSERT INTO TEMP MovementProduct
		 
			INSERT INTO #TempMovementProduct (MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch,PurchaseOrderId,AreaCode)
			Select
				newid() MovementProductId,
				tblMovementProduct.*
			FROM
				(
				SELECT
					DISTINCT pop.PurchaseOrderProduct_ProductConversionRuleId MovementProduct_ProductConversionRuleId,
					t.movement_product_list_id MovementProduct_MovementProductListId,
					pop.PurchaseOrderProductQuantity MovementProductQuantity,
					t.movement_product_list_moduserid MovementProductModUserId,
					GETDATE() MovementProductModDate,
					t.movement_product_list_ddmsiteid MovementProductDDMSiteId,
					t.movement_product_list_ddm_batch MovementProductDDMBatch,
					pop.PurchaseOrderProduct_PurchaseOrderId PurchaseOrderId,
					t.area_code
				FROM
					PurchaseOrderProduct pop
				INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult ispor ON
					ispor.purchase_order_id = pop.PurchaseOrderProduct_PurchaseOrderId
				INNER JOIN #TempMovementProductList t on
				CASE WHEN ISNULL(t.transaction_code,'') <> '' THEN t.transaction_code ELSE t.transaction_ayo_code END =
				CASE WHEN ISNULL(t.transaction_code,	'') <> '' THEN ispor.purchase_order_code	ELSE ispor.ayo_po_code	END 	
				WHERE t.area_code=@areacode
			) tblMovementProduct
		END
			BEGIN --INSERT INTO MOVEMENT
			PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult'
			INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult ([movement_product_list_id], [movement_product_list_moduserid], [movement_product_list_moddate], [movement_product_list_ddmsiteid], [movement_product_list_ddm_batch], [transaction_ayo_code], [transaction_code], [transaction_type], [transaction_product_code], [area_code])
			SELECT [movement_product_list_id], [movement_product_list_moduserid], [movement_product_list_moddate], [movement_product_list_ddmsiteid], [movement_product_list_ddm_batch], [transaction_ayo_code], [transaction_code], [transaction_type], [transaction_product_code], [area_code]
			FROM #TempMovementProductList where area_code=@areacode

			PRINT 'INSERT INTO MovementProductList'
			INSERT INTO MovementProductList (MovementProductListId,MovementProductListModUserId,MovementProductListModDate,MovementProductListDDMSiteId,MovementProductListDDMBatch)
			SELECT movement_product_list_id,movement_product_list_moduserid,movement_product_list_moddate,movement_product_list_ddmsiteid,movement_product_list_ddm_batch
			FROM #TempMovementProductList where area_code=@areacode

			INSERT INTO MovementProduct (MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch)
			SELECT DISTINCT MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch
			FROM #TempMovementProduct where areacode=@areacode

			--select * from #TempMovementProduct

			PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult ENDPOINT FROM'
			--NEWID() MovementEndPointId
			INSERT INTO [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult(MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch,TransactionCode,TransactionType,AreaCode,MovementEndpointTarget)
			SELECT NEWID() MovementEndPointId,tbl_TempMovementProduct.* FROM (
			SELECT 
			DISTINCT
			'O' AS MovementEndPointStockStatus,'C' AS MovementEndPointType,NULL AS MovementEndPoint_BusnOperationSiteId,po.PurchaseOrderOrder_CustomerId AS MovementEndPoint_CustomerId,
			NULL AS MovementEndPoint_EmployeeId,NULL AS MovementEndPoint_LocationId,NULL AS MovementEndPoint_JobFunctionId,NULL AS MovementEndPoint_PositionId,mp.MovementProduct_MovementProductListId AS MovementEndPoint_MovementProductListId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,GETDATE() AS MovementEndPointModDate,mp.MovementProductDDMSiteId AS MovementEndPointDDMSiteId,
			mp.MovementProductDDMBatch AS MovementEndPointDDMBatch, po.PurchaseOrderCode as TransactionCode,'purchase_order' as TransactionType ,mp.areacode  as AreaCode,'from' as MovementEndpointTarget
			FROM PurchaseOrder po with (nolock)
			INNER JOIN  #TempMovementProduct mp ON po.PurchaseOrderId = mp.PurchaseOrderId
			LEFT JOIN MovementEndPoint e WITH (NOLOCK) on e.MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
			--LEFT JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult m on MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
			where e.MovementEndPoint_MovementProductListId IS NULL and mp.areacode=@areacode
			) AS tbl_TempMovementProduct 

			--select * from #TempMovementProduct
			--37FE08AA-A54C-4CFE-A902-8BE65C3D818E
			PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult ENDPOINT TO'
			--select * from [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult
			INSERT INTO [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult(MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch,TransactionCode,TransactionType,AreaCode,MovementEndpointTarget)
			SELECT newid() MovementEndPointId,tbl_endpoint.* FROM (
				SELECT 
				DISTINCT 'O' AS MovementEndPointStockStatus,'P' AS MovementEndPointType,NULL AS MovementEndPoint_BusnOperationSiteId,null AS MovementEndPoint_CustomerId,
				NULL AS MovementEndPoint_EmployeeId,Location.LocationID AS MovementEndPoint_LocationId,NULL AS MovementEndPoint_JobFunctionId,NULL AS MovementEndPoint_PositionId,TRY_CAST(mp.MovementProduct_MovementProductListId AS uniqueidentifier) AS MovementEndPoint_MovementProductListId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,GETDATE() AS MovementEndPointModDate,TRY_CAST(mp.MovementProductDDMSiteId AS uniqueidentifier) AS MovementEndPointDDMSiteId,
				mp.MovementProductDDMBatch AS MovementEndPointDDMBatch,po.PurchaseOrderCode as TransactionCode,'purchase_order' as TransactionType,mp.areacode as AreaCode,'to' as MovementEndpointTarget
				FROM PurchaseOrder po with (nolock)
				INNER JOIN  #TempMovementProduct mp ON po.PurchaseOrderId = mp.PurchaseOrderId
				--LEFT JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult m on MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
				--LEFT JOIN MovementEndPoint e WITH (NOLOCK) on e.MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
				--INNER JOIN CustomerGeoTreeArea with (nolock) ON CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId = po.PurchaseOrderOrder_CustomerId
				--INNER JOIN PositionGeoTreeArea with (nolock) ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
				--INNER JOIN LocationPosition with (nolock) ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = LocationPosition.LocationPosition_PositionId
				--INNER JOIN Location with (nolock) ON Location.LocationId = LocationPosition.LocationPosition_LocationId
				--INNER JOIN LocationType with (nolock) ON Location.Location_LocationTypeId = LocationType.LocationTypeId AND RTRIM(LocationTypeCode) = 'MAIN'
				--where e.MovementEndPoint_MovementProductListId IS NULL and mp.areacode=@areacode
				INNER JOIN dbo.Location ON dbo.Location.Location_BusnOperationSiteId = po.PurchaseOrder_BusinessOperationSiteId
				INNER JOIN dbo.LocationType ON dbo.Location.Location_LocationTypeId = dbo.LocationType.LocationTypeId AND RTRIM(locationtypecode)  = 'MAIN'
				where mp.areacode=@areacode
				AND NOT EXISTS(
					SELECT 1 FROM MovementEndPoint e WITH (NOLOCK) wHERE e.MovementEndPoint_MovementProductListId = mp.MovementProduct_MovementProductListId
				)
			) as tbl_endpoint

			PRINT 'INSERT INTO TABLE MovementEndPoint'
			INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
			SELECT DISTINCT m.MovementEndPointId, M.MovementEndPointStockStatus, m.MovementEndPointType, m.MovementEndPoint_BusnOperationSiteId, m.MovementEndPoint_CustomerId, m.MovementEndPoint_EmployeeId,m.MovementEndPoint_LocationId, m.MovementEndPoint_JobFunctionId,m.MovementEndPoint_PositionId, m.MovementEndPoint_MovementProductListId, m.MovementEndPointModUserId, m.MovementEndPointModDate, m.MovementEndPointDDMSiteId, m.MovementEndPointDDMBatch
			FROM [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult m
			INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode = m.TransactionCode AND m.TransactionType='purchase_order' --and m.area_code = @areacode
			INNER JOIN #TempRawMovement r ON r.purchase_order_code = po.PurchaseOrderCode 
			LEFT JOIN MovementEndPoint mpl ON mpl.MovementEndPoint_MovementProductListId = m.MovementEndPoint_MovementProductListId
			WHERE mpl.MovementEndPoint_MovementProductListId IS NULL and RIGHT(r.area_code,3)=@areacode
			--AND r.MovementEndPoint_MovementProductListId = m.MovementEndPoint_MovementProductListId

			 
			SELECT @movement_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'MOVEMENT'
			SELECT @movement_number_trans=RIGHT(MAX(rtrim(m.movementcode)),7) from Movement m  WITH (ROWLOCK)

			IF(@movement_number_trans > @movement_number_master)
			BEGIN
				PRINT concat('UPDATE Movemetn COUNTER:',@movement_number_master,'-->',@movement_number_trans);
				UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@movement_number_trans WHERE CodeNumberCounterCode = 'MOVEMENT'
			END
			
			INSERT INTO #TempMovementData(MovementId, MovementCode, MovementDescription,MovementDate, MovementReason, MovementStatus,Movement_CancellationReasonId,MovementLegalNumber, Movement_MovementTypeId,
				  MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId,Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
				  MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber,MovementTransportCompanyContractNumber,MovementFrom_JourneyId, MovementTo_JourneyId,
				 Movement_SalesOrderId, Movement_PurchaseOrderId,Movement_ReconciliationId, MovementParent_MovementId,MovementPosted, MovementPrinted,MovementModUserId, MovementModDate,
				  MovementDDMSiteId, MovementDDMBatch,MovementIsPostedToItrack, MovementIsPostedAfterCancellation)
			Select newid() MovementId, 
			CONCAT(RTRIM(RIGHT(MovementTemp.Area_Code,3)),FORMAT((rx.CodeNumberCounterCounter + 1) + (ROW_NUMBER() OVER(ORDER BY MovementTemp.MovementModDate) -1),'0000000')) MovementCode,
			'' MovementDescription, MovementTemp.MovementModDate,
			MovementTemp.MovementReason,MovementTemp.MovementStatus, MovementTemp.Movement_CancellationReasonId,MovementTemp.MovementLegalNumber,MovementTemp.Movement_MovementTypeId,
			MovementTemp.MovementFrom_MovementEndPointId,MovementTemp.MovementTo_MovementEndPointId,
			MovementTemp.MovementRedirect_MovementEndPointId,
			MovementTemp.Movement_TransportCompanyId,
			MovementTemp.MovementTransportCompanyVehiclePlateNumber,
			MovementTemp.MovementTransportCompanyDriverName,
			MovementTemp.MovementTransportCompanyLicenceNumber,
			MovementTemp.MovementTransportCompanyContractNumber,
			MovementTemp.MovementFrom_JourneyId,
			MovementTemp.MovementTo_JourneyId,
			MovementTemp.Movement_SalesOrderId,
			MovementTemp.Movement_PurchaseOrderId,
			MovementTemp.Movement_ReconciliationId,
			MovementTemp.MovementParent_MovementId,
			MovementTemp.MovementPosted,
			MovementTemp.MovementPrinted,
			MovementTemp.MovementModUserId,
			MovementTemp.MovementModDate,
			MovementTemp.MovementDDMSiteId,
			MovementTemp.MovementDDMBatch,
			MovementTemp.MovementIsPostedToItrack,
			MovementTemp.MovementIsPostedAfterCancellation
			FROM (
				SELECT 
				DISTINCT
				r.area_code area_code,
				NULL AS MovementReason,
				CASE 
					WHEN ct.CustomerTypeCode IN ('GT') THEN 'E' ELSE 'C'
				END AS MovementStatus,
				NULL AS Movement_CancellationReasonId,
				NULL AS MovementLegalNumber,
				--'59008C85-8AEA-46BD-9BD6-F51D53EECB60' AS Movement_MovementTypeId,
				CASE 
					WHEN pt.PurchaseTypeCode = 'BOPURCHDMG' THEN 'C95BC0DC-655D-4134-8F29-72653933D326'
					WHEN pt.PurchaseTypeCode = 'BOPURCHEXP' THEN '5F605BF0-8A9C-49EC-B5B1-A8A3B6E1A840'
					WHEN pt.PurchaseTypeCode = 'BOPURCHOK' THEN '90075D97-7E16-4AC3-A663-B69432B65C08'
				END AS Movement_MovementTypeId,
				mf.MovementEndPointId MovementFrom_MovementEndPointId,
				mt.MovementEndPointId MovementTo_MovementEndPointId,
				NULL AS MovementRedirect_MovementEndPointId,
				NULL AS Movement_TransportCompanyId,
				NULL AS MovementTransportCompanyVehiclePlateNumber,
				NULL AS MovementTransportCompanyDriverName,
				NULL AS MovementTransportCompanyLicenceNumber,
				NULL AS MovementTransportCompanyContractNumber,
				NULL AS MovementFrom_JourneyId,
				NULL AS MovementTo_JourneyId,
				NULL AS Movement_SalesOrderId,
				po.PurchaseOrderId Movement_PurchaseOrderId,
				NULL AS Movement_ReconciliationId,
				NULL AS MovementParent_MovementId,
				'0' AS MovementPosted,
				'0' AS MovementPrinted,
				'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementModUserId,
				GETDATE() AS MovementModDate,
				po.PurchaseOrderDDMSiteId AS MovementDDMSiteId,
				po.PurchaseOrderDDMBatch AS MovementDDMBatch,
				'0' AS MovementIsPostedToItrack,
				'0' AS MovementIsPostedAfterCancellation
				FROM 
				PurchaseOrder po WITH (NOLOCK)
				INNER JOIN #TempRawMovement r on r.purchase_order_code = po.PurchaseOrderCode 
				LEFT JOIN PurchaseType pt on pt.PurchaseTypeId = po.PurchaseOrder_PurchaseTypeId 
				INNER JOIN #TempMovementProductList pl on pl.transaction_code = r.purchase_order_code and pl.transaction_type='purchase_order'
				LEFT JOIN MovementProductList mpl on mpl.MovementProductListId = pl.movement_product_list_id
				INNER JOIN Customer ON Customer.CustomerCode = r.customer_code
				INNER JOIN CustomerType ct on ct.CustomerTypeId = Customer.Customer_CustomerTypeId
				INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult mf on po.PurchaseOrderCode  = mf.TransactionCode AND mf.TransactionType ='purchase_order' AND mf.MovementEndPointTarget='from' AND mf.MovementEndPoint_MovementProductListId = pl.movement_product_list_id
				INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult mt on po.PurchaseOrderCode  = mt.TransactionCode AND mt.TransactionType ='purchase_order' AND mt.MovementEndPointTarget='to' AND mt.MovementEndPoint_MovementProductListId = pl.movement_product_list_id
				WHERE pl.area_code=@areacode
				--WHERE mpl.MovementProductListId IS NULL
			) AS MovementTemp
			CROSS APPLY (
				SELECT
				CodeNumberCounterCounter,
				CodeNumberCounterDigitCount
				FROM dbo.CodeNumberCounter c
				WITH (ROWLOCK)  where c.CodeNumberCounterCode='movement'
			) rx

			INSERT INTO movement (MovementId, MovementCode, MovementDescription,MovementDate, MovementReason, MovementStatus,Movement_CancellationReasonId,MovementLegalNumber, Movement_MovementTypeId,
				  MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId,Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
				  MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber,MovementTransportCompanyContractNumber,MovementFrom_JourneyId, MovementTo_JourneyId,
				 Movement_SalesOrderId, Movement_PurchaseOrderId,Movement_ReconciliationId, MovementParent_MovementId,MovementPosted, MovementPrinted,MovementModUserId, MovementModDate,
				  MovementDDMSiteId, MovementDDMBatch,MovementIsPostedToItrack, MovementIsPostedAfterCancellation)
			select MovementId, MovementCode, MovementDescription,MovementDate, MovementReason, MovementStatus,Movement_CancellationReasonId,MovementLegalNumber, Movement_MovementTypeId,
				  MovementFrom_MovementEndPointId,MovementTo_MovementEndPointId,MovementRedirect_MovementEndPointId,Movement_TransportCompanyId, MovementTransportCompanyVehiclePlateNumber,
				  MovementTransportCompanyDriverName,MovementTransportCompanyLicenceNumber,MovementTransportCompanyContractNumber,MovementFrom_JourneyId, MovementTo_JourneyId,
				 Movement_SalesOrderId, Movement_PurchaseOrderId,Movement_ReconciliationId, MovementParent_MovementId,MovementPosted, MovementPrinted,MovementModUserId, MovementModDate,
				  MovementDDMSiteId, MovementDDMBatch,MovementIsPostedToItrack, MovementIsPostedAfterCancellation
			FROM #TempMovementData

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Movement','insert','movement po',getdate())

			SELECT @movement_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'MOVEMENT'
			SELECT @movement_number_trans=RIGHT(MAX(rtrim(m.movementcode)),7) from Movement m  WITH (ROWLOCK)
			IF(@movement_number_trans > @movement_number_master)
			BEGIN
				PRINT concat('UPDATE Movemetn COUNTER:',@movement_number_master,'-->',@movement_number_trans);
				UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@movement_number_trans WHERE CodeNumberCounterCode = 'MOVEMENT'
			END

			PRINT 'INSERT LOG STATUS MOVEMENT'
			INSERT INTO MovementStatusLog(MovementStatusLogId,MovementStatusLog_MovementId,MovementStatusLogStatus,MovementStatusLogModUserId,MovementStatusLogModDate,MovementStatusLogDDMSiteId,MovementStatusLogDDMBatch)
			SELECT NewID() MovementStatusLogId, m.MovementId MovementStatusLog_MovementId, 'C' MovementStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' MovementStatusLogModUserId,GETDATE() MovementStatusLogModDate,m.MovementDDMSiteId MovementStatusLogDDMSiteId,m.MovementDDMBatch MovementStatusLogDDMBatch
			FROM #TempMovementData m
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'MovementStatusLog','insert','',getdate())
			TRUNCATE TABLE #TempMovementData
		END
		END
	END TRY
	BEGIN CATCH
			-- Custom error message for the log table insert
		set @so_err = 'Error in PO Movement: ' + @areacode + ' ' + ERROR_MESSAGE();
		THROW 50000, @so_err, 1;
	END CATCH

	--BEGIN TRY --UPDATE CREDIT LIMIT
	--	UPDATE customer
 --       SET CustomerAvailableCreditNote = CustomerAvailableCreditNote - PurchaseOrderNetAmountDocCur
 --       FROM customer
 --       INNER JOIN purchaseOrder
 --         ON purchaseOrder.PurchaseOrderOrder_CustomerId = customer.customerid
 --       WHERE purchaseOrder.purchaseorderId = (
	--		select distinct pr.PurchaseOrderId FROM [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrder_iSMS pr 
	--		INNER JOIN [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderResult r on pr.AyoPOCode = r.ayo_po_code
	--		WHERE right(r.area_code,3) = @areacode
	--	)
	--END TRY
	--BEGIN CATCH
 --       -- Custom error message for the log table insert
 --       set @so_err = 'Error in update credit limit: ' + ERROR_MESSAGE();
 --       THROW 50000, @so_err, 1;
 --   END CATCH;

	BEGIN TRY --CALL SP sp_iSMSBV1_PurchaseOrderCreditNoteTemp
		PRINT 'CALL SP sp_iSMSBV1_PurchaseOrderCreditNoteTemp'
		exec [ISMSINTDB_ID].dbo.[sp_iSMSBV1_PurchaseOrderCreditNoteTemp] @Environment=@env
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in CALL SP sp_iSMSBV1_PurchaseOrderCreditNoteTemp: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO CREDIT NOTE
		PRINT 'INSERT INTO CREDIT NOTE'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw pcn WITH (NOLOCK) WHERE ISNULL(pcn.credit_note_code,'') ='' and SUBSTRING(pcn.credit_note_legal_number,2,3)=@areacode)
		BEGIN
			INSERT INTO CreditNote([CreditNoteId], [CreditNoteCode], [CreditNoteIssueDate], [CreditNoteLegalNumber], [CreditNote_PurchaseOrderId], [CreditNote_BusnOperationSiteId], [CreditNoteDocumentCurrency_CurrencyId], [CreditNoteNetAmountDocCur], [CreditNoteOutStandingAmountDocCur], [CreditNoteBaseCurrency_CurrencyId], [CreditNoteNetAmountBasCur], [CreditNoteOriginal_CurrencyId], [CreditNoteSecondaryBase_CurrencyId], [CreditNoteNetAmountSbsCur], [CreditNote_PurchaseTypeId], [CreditNoteBilling_CustomerId], [CreditNotePaying_CustomerId], [CreditNote_PriceListId], [CreditNotePosted], [CreditNotePrinted], [CreditNote_CancellationReasonId], [CreditNotePurchaseOrderCopy], [CreditNoteAutoNumber], [CreditNoteSkipLegalNumber], [CreditNotePrefixCounter], [CreditNotePositionSpecificCounter], [CreditNoteDueDate], [CreditNoteStatus], [CreditNoteModUserId], [CreditNoteModDate], [CreditNoteDDMSiteId], [CreditNoteDDMBatch], [CreditNoteCustomerInvoiceNumber], [CreditNoteCustomerInvoiceTaxNumber], [CreditNoteCustomerNotaReturnNumber], [CreditNoteCustomerIsPKP], [CreditNoteCustomerIsBuyBack], [CreditNoteCustomerNotaReturnTaxNumber])
			SELECT [CreditNoteId], [CreditNoteCode], [CreditNoteIssueDate], [CreditNoteLegalNumber], [CreditNote_PurchaseOrderId], [CreditNote_BusnOperationSiteId], [CreditNoteDocumentCurrency_CurrencyId], [CreditNoteNetAmountDocCur], 
			[CreditNoteOutStandingAmountDocCur], [CreditNoteBaseCurrency_CurrencyId], [CreditNoteNetAmountBasCur], [CreditNoteOriginal_CurrencyId], [CreditNoteSecondaryBase_CurrencyId], [CreditNoteNetAmountSbsCur], 
			[CreditNote_PurchaseTypeId], [CreditNoteBilling_CustomerId], [CreditNotePaying_CustomerId], [CreditNote_PriceListId], [CreditNotePosted], [CreditNotePrinted], [CreditNote_CancellationReasonId], 
			[CreditNotePurchaseOrderCopy], [CreditNoteAutoNumber], [CreditNoteSkipLegalNumber], [CreditNotePrefixCounter], [CreditNotePositionSpecificCounter], [CreditNoteDueDate], [CreditNoteStatus],
			[CreditNoteModUserId], [CreditNoteModDate], [CreditNoteDDMSiteId], [CreditNoteDDMBatch], [CreditNoteCustomerInvoiceNumber], [CreditNoteCustomerInvoiceTaxNumber], [CreditNoteCustomeraReturnNumber], [CreditNoteCustomerIsPKP], [CreditNoteCustomerIsBuyBack], [CreditNoteCustomeraReturnTaxNumber]
			FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS sms 
			WHERE sms.areacode= @areacode and sms.AyoCreditNoteLog is null

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','insert','',getdate())

			INSERT INTO CreditNoteStatusLog(CreditNoteStatusLogId,CreditNoteStatusLog_CreditNoteId,CreditNoteStatusLogStatus,CreditNoteStatusLogModUserId,CreditNoteStatusLogModDate,CreditNoteStatusLogDDMSiteId,CreditNoteStatusLogDDMBatch)
			SELECT newid() CreditNoteStatusLogId,sms.CreditNoteId CreditNoteStatusLog_CreditNoteId, sms.CreditNoteStatus CreditNoteStatusLogStatus,sms.CreditNoteModUserId CreditNoteStatusLogModUserId,GETDATE() CreditNoteStatusLogModDate,sms.[CreditNoteDDMSiteId] CreditNoteStatusLogDDMSiteId, sms.[CreditNoteDDMBatch] CreditNoteStatusLogDDMBatch
			FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS sms 
			WHERE sms.areacode= @areacode and sms.AyoCreditNoteLog is null 

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteStatusLog','insert','',getdate())
		END
		PRINT 'INSERT INTO CREDIT NOTE DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in INSERT INTO CREDIT NOTE: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT INTO CREDIT NOTE LOG TRANS
		PRINT 'INSERT INTO CREDIT NOTE LOG TRANS'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw pcn WITH (NOLOCK) WHERE ISNULL(pcn.credit_note_code,'') ='' and SUBSTRING(pcn.credit_note_legal_number,2,3)=@areacode)
		BEGIN
			INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult([credit_note_id], [credit_note_code], [purchase_order_code], [customer_code], [credit_note_legal_number], [credit_note_issue_date], [credit_note_status], [cancellation_reason], [ayo_po_code], [ayo_credit_note_code], [updated_at], [csv_filename], [file_sequence], [area_code])
			select isms.CreditNoteId credit_note_id,isms.CreditNoteCode credit_note_code,ispor.purchase_order_code [purchase_order_code], ispocnr.[customer_code], [credit_note_legal_number], [credit_note_issue_date], [credit_note_status], ispocnr.[cancellation_reason], ispocnr.[ayo_po_code], ispocnr.[ayo_credit_note_code], ispocnr.[updated_at], ispocnr.[csv_filename], ispocnr.[file_sequence], isms.areacode
			from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw ispocnr 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS isms on isms.AyoCreditNoteCode  = ispocnr.ayo_credit_note_code 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult ispor on ispor.ayo_po_code = ispocnr.ayo_po_code 
			WHERE isms.AreaCode = @areacode AND isms.AyoCreditNoteLog IS NULL

			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_PurchaseOrderCreditNoteResult','insert','',getdate())
		END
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
		SELECT @cn_number_trans=RIGHT(MAX(RTRIM(CreditNoteCode)),7) from CreditNote WITH (ROWLOCK) 
		PRINT CONCAT(@cn_number_master,'=>',@cn_number_trans)
		IF(@cn_number_trans > @cn_number_master)
		BEGIN
			PRINT concat('UPDATE CREDIT NOTE COUNTER:',@cn_number_master,'-->',@cn_number_trans);
			--UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@cn_number_trans WHERE CodeNumberCounterCode = 'CREDITNOTE'
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in Credit note counter: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	-- BEGIN TRY --UPDATE CREDIT NOTE STATUS CANCEL
	-- 	PRINT 'UPDATE CREDIT NOTE STATUS CANCEL'
	-- 	IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw pcn WITH (NOLOCK) WHERE pcn.credit_note_status= 'X' and SUBSTRING(pcn.credit_note_legal_number,2,3)=@areacode)
	-- 	BEGIN
	-- 		UPDATE cn
	-- 		SET cn.CreditNoteStatus = 'X'
	-- 		FROM CreditNote cn 
	-- 		--INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS sms ON sms.CreditNoteId = cn.CreditNoteId 
	-- 		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult cnr ON cnr.credit_note_id  = cn.CreditNoteId 
	-- 		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw raw on 
	-- 		CASE 
	-- 			WHEN ISNULL(raw.credit_note_code,'') <> '' THEN raw.credit_note_code ELSE raw.ayo_credit_note_code 
	-- 		END = 
	-- 		CASE 
	-- 			WHEN ISNULL(raw.credit_note_code,'') <> '' THEN cnr.credit_note_code ELSE cnr.ayo_credit_note_code 
	-- 		END
	-- 		WHERE cnr.area_code=@areacode ANd raw.credit_note_status ='X'
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','canceled',getdate())

	-- 		INSERT INTO CreditNoteStatusLog(CreditNoteStatusLogId,CreditNoteStatusLog_CreditNoteId,CreditNoteStatusLogStatus,CreditNoteStatusLogModUserId,CreditNoteStatusLogModDate,CreditNoteStatusLogDDMSiteId,CreditNoteStatusLogDDMBatch)
	-- 		SELECT
	-- 		NEWID() CreditNoteStatusLogId,cn.CreditNoteId CreditNoteStatusLog_CreditNoteId, cn.CreditNoteStatus CreditNoteStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' CreditNoteStatusLogModUserId,getdate() CreditNoteStatusLogModDate,cn.CreditNoteDDMSiteId CreditNoteStatusLogDDMSiteId, cn.CreditNoteDDMBatch CreditNoteStatusLogDDMBatch 
	-- 		FROM CreditNote cn 
	-- 		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult cnr ON cnr.credit_note_id  = cn.CreditNoteId 
	-- 		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw raw on 
	-- 		CASE 
	-- 			WHEN ISNULL(raw.credit_note_code,'') <> '' THEN raw.credit_note_code ELSE raw.ayo_credit_note_code 
	-- 		END = 
	-- 		CASE 
	-- 			WHEN ISNULL(raw.credit_note_code,'') <> '' THEN cnr.credit_note_code ELSE cnr.ayo_credit_note_code 
	-- 		END
	-- 		WHERE cnr.area_code=@areacode ANd raw.credit_note_status ='X'
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteStatusLog','insert','',getdate())

	-- 		DELETE FROM CreditNoteInvoice
	-- 		WHERE CreditNoteInvoice_CreditNoteId IN(
	-- 			SELECT DISTINCT cnr.credit_note_id 
	-- 			from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult cnr 
	-- 			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw raw on 
	-- 			CASE 
	-- 				WHEN ISNULL(raw.credit_note_code,'') <> '' THEN raw.credit_note_code ELSE raw.ayo_credit_note_code 
	-- 			END = 
	-- 			CASE 
	-- 				WHEN ISNULL(raw.credit_note_code,'') <> '' THEN cnr.credit_note_code ELSE cnr.ayo_credit_note_code 
	-- 			END
			 
	-- 			WHERE cnr.area_code=@areacode ANd raw.credit_note_status ='X'
	-- 		)
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteInvoice','delete','',getdate())
	-- 	END 
	-- 	PRINT 'UPDATE CREDIT NOTE STATUS CANCEL DONE'
	-- END TRY
	-- BEGIN CATCH
    --     -- Custom error message for the log table insert
    --     set @so_err = 'Error in UPDATE CREDIT NOTE STATUS CANCEL: ' + @areacode + ' ' + ERROR_MESSAGE();
    --     THROW 50000, @so_err, 1;
    -- END CATCH;

	-- BEGIN TRY --Update Credit Limit
	-- 	PRINT 'Update Credit Limit'
	-- 	IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw pcn WITH (NOLOCK) WHERE pcn.credit_note_status= 'X' and SUBSTRING(pcn.credit_note_legal_number,2,3)=@areacode)
	-- 	BEGIN
	-- 		UPDATE c
	-- 		SET c.CustomerAvailableCreditNote = c.CustomerAvailableCreditNote - ISNULL((
	-- 			  select sum(isnull(P.PurchaseOrderNetAmountDocCur,0)) from 
	-- 			  ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS x
	-- 			  INNER JOIN PurchaseOrder p WITH (NOLOCK) on p.PurchaseOrderId = x.CreditNote_PurchaseOrderId
	-- 			  WHERE p.PurchaseOrderOrder_CustomerId = c.customerid
	-- 		),0)
	-- 		--select CustomerAvailableCreditNote,PurchaseOrder.PurchaseOrderNetAmountDocCur
	-- 		FROM customer c
	-- 		INNER JOIN PurchaseOrder ON PurchaseOrderOrder_CustomerId = c.customerid
	-- 		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS sms  ON PurchaseOrder.PurchaseOrderId = sms.CreditNote_PurchaseOrderId
	-- 		where sms.AreaCode = @areacode AND sms.AyoCreditNoteLog IS NULL
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Customer','update','update limit',getdate())
	-- 	END
	-- END TRY
	-- BEGIN CATCH
    --     -- Custom error message for the log table insert
    --     set @so_err = 'Error in Update Credit Limit: ' + @areacode + ' ' + ERROR_MESSAGE();
    --     THROW 50000, @so_err, 1;
    -- END CATCH;

	BEGIN TRY --LOG INSERT CREDIT NOTE STATUS
		PRINT 'LOG INSERT CREDIT NOTE STATUS'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw pcn WITH (NOLOCK) WHERE pcn.credit_note_status<> 'X' and SUBSTRING(pcn.credit_note_legal_number,2,3)=@areacode)
		BEGIN
			INSERT INTO CreditNoteStatusLog (CreditNoteStatusLogId, CreditNoteStatusLogStatus, CreditNoteStatusLog_CreditNoteId, CreditNoteStatusLogModUserId, CreditNoteStatusLogModDate, CreditNoteStatusLogDDMSiteId, CreditNoteStatusLogDDMBatch)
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
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteStatusLog','insert','',getdate())
		END
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in LOG INSERT CREDIT NOTE: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --UPDATE CREDIT NOTE CANCEL
		PRINT 'UPDATE STATUS CREDIT NOTE CANCEL'
		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw pcn WITH (NOLOCK) WHERE pcn.credit_note_status= 'X' and SUBSTRING(pcn.credit_note_legal_number,2,3)=@areacode)
		BEGIN
			Update i 
			SET i.CreditNoteStatus = issoir.credit_note_status , i.CreditNoteModDate  = GETDATE(), i.CreditNoteModUserId  ='EA8DA450-4564-4359-9D08-DCDB3591AD16',
			i.CreditNote_CancellationReasonId  = cr.CancellationReasonId 
			from CreditNote i 
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw issoir ON i.CreditNoteLegalNumber = issoir.credit_note_legal_number  
			LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(issoir.cancellation_reason) 
			WHERE issoir.credit_note_status ='X' and i.CreditNoteStatus  <> 'X'  and LEFT(issoir.purchase_order_code,3) =@areacode
			
			PRINT 'UPDATE OUTSTANDING AMOUNT'
			-- UPDATE cn 
			-- set cn.CreditNoteOutStandingAmountDocCur = ISNULL(cn.CreditNoteOutStandingAmountDocCur,0)+isnull(tbl.allocated_amount,0)
			-- from CreditNote cn 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,i.CreditNoteCode credit_note_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw issoir
			-- 	INNER JOIN CreditNote i with (nolock) ON RTRIM(i.CreditNoteLegalNumber) = RTRIM(issoir.credit_note_legal_number)
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_CreditNoteId = i.CreditNoteId
			-- 	WHERE LEFT(i.CreditNoteCode ,3) =@areacode and issoir.credit_note_status  ='X'
			-- 	GROUP BY i.CreditNoteCode

			-- ) tbl 
			-- WHERE RTRIM(cn.CreditNoteCode) = tbl.credit_note_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','outstanding',getdate())

			-- UPDATE i
			-- SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) + ISNULL(tbl.allocated_amount,0)
			-- FROM Invoice i 
			-- CROSS APPLY (
			-- 	SELECT 
			-- 	sum(cni.CreditNoteInvoiceAmountDocCur) allocated_amount,ix.InvoiceCode invoice_code
			-- 	from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw issoir
			-- 	INNER JOIN CreditNote i with (nolock) ON RTRIM(i.CreditNoteLegalNumber) = RTRIM(issoir.credit_note_legal_number)
			-- 	INNER JOIN CreditNoteInvoice cni WITH (NOLOCK) on cni.CreditNoteInvoice_CreditNoteId = i.CreditNoteId
			-- 	INNER JOIN Invoice ix WITH (NOLOCK) ON ix.InvoiceId = cni.CreditNoteInvoice_InvoiceId
			-- 	WHERE LEFT(i.CreditNoteCode ,3) =@areacode and issoir.credit_note_status  ='X'
			-- 	GROUP BY ix.InvoiceCode
			-- ) tbl
			-- where RTRIM(i.InvoiceCode)  = tbl.invoice_code
			-- INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','outstanding',getdate())
			
			PRINT 'UPDATE OUTSTANDING AMOUNT DONE'

			DELETE FROM CreditNoteInvoice
			WHERE CreditNoteInvoice_CreditNoteId  IN(
				SELECT DISTINCT i.CreditNoteId  
				from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw issoir
				INNER JOIN CreditNote i with (nolock) ON RTRIM(i.CreditNoteLegalNumber) = RTRIM(issoir.credit_note_legal_number)
				WHERE LEFT(i.CreditNoteCode ,3) =@areacode and issoir.credit_note_status  ='X'
			)

		END
		PRINT 'UPDATE STATUS CREDIT NOTE CANCEL DONE'
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteInvoice','update','',getdate())

		PRINT 'ADD LOG CREDIT NOTE STATUS'
		INSERT INTO CreditNoteStatusLog(CreditNoteStatusLogId,CreditNoteStatusLog_CreditNoteId,CreditNoteStatusLogStatus,CreditNoteStatusLogModUserId,CreditNoteStatusLogModDate,CreditNoteStatusLogDDMSiteId,CreditNoteStatusLogDDMBatch)
		SELECT NEWID() CreditNoteStatusLogId, i.CreditNoteId CreditNoteStatusLog_CreditNoteId, i.CreditNoteStatus CreditNoteStatusLogStatus,'EA8DA450-4564-4359-9D08-DCDB3591AD16' CreditNoteStatusLogModUserId, GETDATE() CreditNoteStatusLogModDate,i.CreditNoteDDMSiteId CreditNoteStatusLogDDMSiteId, i.CreditNoteDDMBatch CreditNoteStatusLogDDMBatch
		from CreditNote i 
		INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw issoir ON i.CreditNoteLegalNumber = issoir.credit_note_legal_number  
		LEFT JOIN CancellationReason cr ON RTRIM(cr.CancellationReasonDescription) = RTRIM(issoir.cancellation_reason) 
		WHERE issoir.credit_note_status ='X' and i.CreditNoteStatus  <> 'X'  and LEFT(issoir.purchase_order_code,3) =@areacode
		
		DELETE FROM CreditNoteInvoice
		WHERE CreditNoteInvoice_CreditNoteId  IN(
			SELECT DISTINCT i.CreditNoteId  
			from ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw issoir
			INNER JOIN CreditNote i with (nolock) ON RTRIM(i.CreditNoteLegalNumber) = RTRIM(issoir.credit_note_legal_number)
			WHERE LEFT(i.CreditNoteCode ,3) =@areacode and issoir.credit_note_status  ='X'
		)
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteStatus','insert','',getdate())
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in UPDATE CREDIT NOTE CANCEL: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	BEGIN TRY --INSERT CREDIT NOTE PRODUCT
		PRINT 'INSERT CREDIT NOTE PRODUCT'

		IF EXISTS(SELECT 1 FROM ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw pcn WITH (NOLOCK) WHERE ISNULL(pcn.credit_note_code,'')  = '' AND pcn.credit_note_status <> 'X' and SUBSTRING(pcn.credit_note_legal_number,2,3)=@areacode)
		BEGIN
			INSERT INTO CreditNoteProduct(CreditNoteProductId,CreditNoteProduct_CreditNoteId,CreditNoteProduct_ProductConversionRuleId,CreditNoteProductGrossAmountOrgCur,CreditNoteProductGrossAmountDocCur,CreditNoteProductGrossAmountBasCur,CreditNoteProductGrossAmountSbsCur,
			CreditNoteProductNetAmountDocCur,CreditNoteProductNetAmountBasCur,CreditNoteProductNetAmountSbsCur,CreditNoteProductQuantity,CreditNoteProduct_CreditNoteProductId,CreditNoteProductNetAmountOrgCur,
			CreditNoteProductRemainingQuantity,CreditNoteProductModUserId,CreditNoteProductModDate,CreditNoteProductDDMSiteId,CreditNoteProductDDMBatch)
			
			select 
			NEWID() CreditNoteProductId, t.CreditNoteId CreditNoteProduct_CreditNoteId,pr.ProductConversionRuleId CreditNoteProduct_ProductConversionRuleId,
			sopr.price CreditNoteProductGrossAmountOrgCur,sopr.price CreditNoteProductGrossAmountDocCur,sopr.price CreditNoteProductGrossAmountBasCur,
			sopr.price CreditNoteProductGrossAmountSbsCur,sopr.price CreditNoteProductNetAmountDocCur,sopr.price CreditNoteProductNetAmountBasCur,
			sopr.price CreditNoteProductNetAmountSbsCur,sopr.quantity CreditNoteProductQuantity, NULL CreditNoteProduct_CreditNoteProductId,
			sopr.price CreditNoteProductNetAmountOrgCur,sopr.quantity CreditNoteProductRemainingQuantity,'EA8DA450-4564-4359-9D08-DCDB3591AD16' CreditNoteProductModUserId, 
			GETDATE() CreditNoteProductModDate,ddm.SiteInfo_DDMSiteId CreditNoteProductDDMSiteId, ddm.SiteInfoDDMBatch CreditNoteProductDDMBatch

			from [ISMSINTDB_ID].[dbo].iSMSBV1_PurchaseOrderCreditNote_iSMS t with (nolock)
			INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteProductRaw sopr on sopr.credit_note_code  = t.CreditNoteCode 
			INNER JOIN Product p with (nolock) on p.productcode = sopr.product_code
			INNER JOIN ProductConversionRule pr with (nolock) ON p.ProductId = pr.ProductConversionRule_ProductId
			INNER JOIN UnitOfMeasure um with (nolock) ON pr.ProductConversionRule_UnitOfMeasureId = um.UnitOfMeasureId AND um.UnitOfMeasureCode = 'PACK' 
			CROSS APPLY (SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch FROM dbo.SiteInfo WITH (NOLOCK) WHERE RIGHT(SiteInfoDDMSiteDescription,3) = @areacode) ddm
			WHERE rtrim(T.AreaCode) = @areacode AND ISNULL(sopr.credit_note_code,'') = '' and t.CreditNoteStatus ='C'
			AND NOT EXISTS (
				SELECT 1 FROM CreditNoteProduct ip with (nolock) where ip.CreditNoteProduct_CreditNoteId  =t.CreditNoteId  
				and ip.CreditNoteProduct_ProductConversionRuleId  =pr.ProductConversionRuleId  
			)
			AND EXISTS (
				SELECT  1 FROM CreditNote i with (nolock)
				INNER JOIN PurchaseOrder po with (nolock) on i.CreditNote_PurchaseOrderId = po.PurchaseOrderId  
				where po.PurchaseOrderCode  = sopr.purchase_order_code  and i.CreditNoteCode  = t.CreditNoteCode 
			)
			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteProduct','insert','',getdate())
		END
		PRINT 'INSERT CREDIT NOTE PRODUCT DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in LOG INSERT CREDIT NOTE PRODUCT: ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;
    
	BEGIN TRY -- INSERT INTO CREDIT NOTE INVOICE
		PRINT 'INSERT INTO CREDIT NOTE INVOICE'
		IF EXISTS(SELECT 1 FROM  ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw)
		BEGIN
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
			LEFT JOIN CreditNoteInvoice cni WITH (NOLOCK) ON cni.CreditNoteInvoice_InvoiceId = issoir.invoice_id AND cni.CreditNoteInvoice_CreditNoteId = ispocnr.credit_note_id
			WHERE RIGHT(ispocnr.area_code,3) = @areacode and cni.CreditNoteInvoiceId IS NULL
		) AS tblx
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNoteInvoice','insert','',getdate())
		END
		PRINT 'INSERT INTO CREDIT NOTE INVOICE DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in INSERT CREDIT NOTE INVOICE: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	-- BEGIN TRY --UPDATE OUTSTANDING AMOUNT CREDIT NOTE-INVOICE
	-- 	IF EXISTS(SELECT 1 FROM  ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw icn)
	-- 	BEGIN
	-- 		BEGIN --UPDATE OUTSTANDING AMOUNT MYHERO
	-- 			PRINT 'UPDATE OUTSTANDING AMOUNT'
	-- 			UPDATE cn 
	-- 			set cn.CreditNoteOutStandingAmountDocCur = ISNULL(cn.CreditNoteOutStandingAmountDocCur,0)-isnull(tbl.allocated_amount,0)
	-- 			from CreditNote cn 
	-- 			CROSS APPLY (
	-- 				SELECT SUM(isicnr.allocated_amount) allocated_amount,isicnr.credit_note_code  
	-- 				FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr 
	-- 				WHERE isicnr.credit_note_code = cn.CreditNoteCode AND LEFT(isicnr.credit_note_code,3) = @areacode AND ISNULL(isicnr.ayo_invoice_code,'') = '' 
	-- 				group by isicnr.credit_note_code
	-- 			) tbl 
	-- 			WHERE RTRIM(cn.CreditNoteCode) = tbl.credit_note_code
	-- 			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','outstanding',getdate())

	-- 			UPDATE i
	-- 			SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) - ISNULL(tbl.allocated_amount,0)
	-- 			FROM Invoice i 
	-- 			CROSS APPLY (
	-- 				SELECT SUM(isicnr.allocated_amount) allocated_amount, isicnr.invoice_code  
	-- 				FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr 
	-- 				WHERE isicnr.invoice_code = i.InvoiceCode  AND LEFT(isicnr.invoice_code,3) = @areacode AND ISNULL(isicnr.ayo_invoice_code,'') = '' 
	-- 				group by isicnr.invoice_code 
	-- 			) tbl
	-- 			where RTRIM(i.InvoiceCode)  = tbl.invoice_code
	-- 			INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','outstanding',getdate())
	-- 			PRINT 'UPDATE OUTSTANDING AMOUNT DONE'
	-- 		END

	-- 	BEGIN --UPDATE OUTSTANDING AMOUNT - PRINCIPLE
	-- 		PRINT 'UPDATE OUTSTANDING AMOUNT - PRINCIPLE'
	-- 		UPDATE cn 
	-- 		set cn.CreditNoteOutStandingAmountDocCur = ISNULL(cn.CreditNoteOutStandingAmountDocCur,0)-isnull(tbl.allocated_amount,0)
	-- 		from CreditNote cn 
	-- 		CROSS APPLY (
	-- 		   SELECT SUM(isicnr.allocated_amount) allocated_amount,isicnr.credit_note_code  
	-- 		   FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr 
	-- 		   INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteResult cnr on cnr.credit_note_code = cn.CreditNoteCode 
	-- 		   WHERE isicnr.credit_note_code = cn.CreditNoteCode AND LEFT(isicnr.credit_note_code,3) = @areacode AND ISNULL(isicnr.ayo_invoice_code,'') <> '' 
	-- 		   group by isicnr.credit_note_code
	-- 		) tbl 
	-- 		WHERE RTRIM(cn.CreditNoteCode) = tbl.credit_note_code
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'CreditNote','update','outstanding',getdate())

	-- 		UPDATE i
	-- 		SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) - ISNULL(tbl.allocated_amount,0)
	-- 		FROM Invoice i 
	-- 		CROSS APPLY (
	-- 		   SELECT SUM(isicnr.allocated_amount) allocated_amount, isicnr.invoice_code  
	-- 		   FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr 
	-- 		   INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteResult cnr ON cnr.invoice_code = i.InvoiceCode 
	-- 		   WHERE isicnr.invoice_code = i.InvoiceCode  AND LEFT(isicnr.invoice_code,3) = @areacode AND ISNULL(isicnr.ayo_invoice_code,'') <> '' 
	-- 		   group by isicnr.invoice_code 
	-- 		) tbl
	-- 		where RTRIM(i.InvoiceCode)  = tbl.invoice_code
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','outstanding',getdate())
	-- 		PRINT 'UPDATE OUTSTANDING AMOUNT - MYHERO DONE'
	-- 	END
	-- 	END
	-- END TRY
	-- BEGIN CATCH
    --     -- Custom error message for the log table insert
    --     set @so_err = 'Error in LOG UPDATE OUTSTANDING AMOUNT: ' + @areacode + ' ' + ERROR_MESSAGE();
    --     THROW 50000, @so_err, 1;
    -- END CATCH;

	-- BEGIN TRY --UPDATE OUTSTANDING AMOUNT RECEIPT-INVOICE
	-- 	IF EXISTS(SELECT 1 FROM  ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw ip)
	-- 	BEGIN
	-- 		BEGIN --UPDATE OUTSTANDING AMOUNT RECEIPT-INVOICE MYHERO
	-- 		PRINT 'UPDATE OUTSTANDING AMOUNT RECEIPT-INVOICE MYHERO'
	-- 		UPDATE ri 
	-- 		set ri.ReceiptOutstandingAmountDocCur = ISNULL(ri.ReceiptOutstandingAmountDocCur,0)-isnull(tbl.allocated_amount,0),
	-- 		ri.ReceiptModDate= GETDATE(), ri.ReceiptModUserId  ='EA8DA450-4564-4359-9D08-DCDB3591AD16'
	-- 		from Receipt ri 
	-- 		CROSS APPLY (
	-- 		   SELECT SUM(isicnr.allocated_amount) allocated_amount,isicnr.receipt_code 
	-- 		   FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw isicnr WITH (NOLOCK)
	-- 		   WHERE ri.ReceiptCode = isicnr.receipt_code AND LEFT(isicnr.receipt_code,3) = @areacode AND ISNULL(isicnr.ayo_receipt_code,'') =''
	-- 		   group by isicnr.receipt_code
	-- 		) tbl 
	-- 		WHERE RTRIM(ri.ReceiptCode) = tbl.receipt_code
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Receipt','update','',getdate())
	-- 		--select * from ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw isicnr

	-- 		UPDATE i
	-- 		SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) - ISNULL(tbl.allocated_amount,0)
	-- 		FROM Invoice i 
	-- 		CROSS APPLY (
	-- 		   SELECT SUM(isicnr.allocated_amount) allocated_amount, isicnr.invoice_code  
	-- 		   FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw isicnr 
	-- 		   WHERE isicnr.invoice_code = i.InvoiceCode AND LEFT(isicnr.invoice_code,3) = @areacode AND ISNULL(isicnr.ayo_invoice_code,'') =''
	-- 		   group by isicnr.invoice_code 
	-- 		) tbl
	-- 		where RTRIM(i.InvoiceCode)  = tbl.invoice_code
	-- 		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','',getdate())
	-- 		PRINT 'UPDATE OUTSTANDING AMOUNT RECEIPT-INVOICE MYHERO DONE'
	-- 	END
	-- 		BEGIN --UPDATE OUTSTANDING AMOUNT RECEIPT-INVOICE PRINCIPLE
		
	-- 	UPDATE ri 
	-- 	set ri.ReceiptOutstandingAmountDocCur = ISNULL(ri.ReceiptOutstandingAmountDocCur,0)-isnull(tbl.allocated_amount,0),
	-- 	ri.ReceiptModDate  = GETDATE(), ri.ReceiptModUserId  ='EA8DA450-4564-4359-9D08-DCDB3591AD16'
	-- 	from Receipt ri 
	-- 	CROSS APPLY (
	-- 	   SELECT SUM(isicnr.allocated_amount) allocated_amount,isicnr.receipt_code 
	-- 	   FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw isicnr WITH (NOLOCK)
	-- 	   INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentResult pr WITH (NOLOCK) ON pr.ayo_receipt_code = isicnr.ayo_receipt_code 
	-- 	   WHERE ri.ReceiptCode = isicnr.receipt_code AND ISNULL(isicnr.ayo_invoice_code,'') <> ''
	-- 	   AND LEFT(isicnr.receipt_code,3) = @areacode   
	-- 	   group by isicnr.receipt_code
	-- 	) tbl 
	-- 	WHERE RTRIM(ri.ReceiptCode) = tbl.receipt_code
	-- 	INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Receipt','update','',getdate())
	-- 	--select * from ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw isicnr

	-- 	UPDATE i
	-- 	SET i.InvoiceOutStandingAmountDocCur = ISNULL(i.InvoiceOutStandingAmountDocCur,0) - ISNULL(tbl.allocated_amount,0)
	-- 	FROM Invoice i 
	-- 	CROSS APPLY (
	-- 	   SELECT SUM(isicnr.allocated_amount) allocated_amount, isicnr.invoice_code  
	-- 	   FROM ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw isicnr 
	-- 	   INNER JOIN ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentResult pr WITH (NOLOCK) on pr.ayo_invoice_code  = isicnr.ayo_invoice_code 
	-- 	   WHERE isicnr.invoice_code = i.InvoiceCode AND LEFT(isicnr.invoice_code,3) = @areacode AND ISNULL(isicnr.ayo_invoice_code,'') <> ''
	-- 	   group by isicnr.invoice_code 
	-- 	) tbl
	-- 	where RTRIM(i.InvoiceCode)  = tbl.invoice_code
	-- 	INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'Invoice','update','',getdate())
	-- 	END
	-- 	END
	-- END TRY
	-- BEGIN CATCH
    --     -- Custom error message for the log table insert
    --     set @so_err = 'Error in LOG UPDATE OUTSTANDING AMOUNT RECEIPT-INVOICE: ' + @areacode + ' ' + ERROR_MESSAGE();
    --     THROW 50000, @so_err, 1;
    -- END CATCH;

	BEGIN TRY --INSERT INTO INVOICE LOG
		PRINT 'INSERT INTO CREDITNOTE INVOICE LOG'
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
		INSERT INTO #TempLogActivityJob(area,database_name,filename,table_name,action_type,descsription,created_at) VALUES(@areacode,@dbname,@filename,'iSMSBV1_InvoiceCreditNoteResult','insert','',getdate())
		PRINT 'INSERT INTO CREDITNOTE INVOICE LOG DONE'
	END TRY
	BEGIN CATCH
        -- Custom error message for the log table insert
        set @so_err = 'Error in INSERT CREDITNOTE INVOICE LOG: ' + @areacode + ' ' + ERROR_MESSAGE();
        THROW 50000, @so_err, 1;
    END CATCH;

	INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_LogInboundTransaction(area,database_name,filename,table_name,action_type,descsription,created_at)
	SELECT area,database_name,filename,table_name,action_type,descsription,created_at
	FROM #TempLogActivityJob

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

	insert into @ErrorLog(area_code,[file_name],exec_start,exec_end,msg) values(@areacode,@filename,@start_job,GETDATE(),@ErrorMessage);

	IF @@TRANCOUNT > 0
	BEGIN
		PRINT 'ROLLBACK TRANSACTION'
		print @ErrorMessage
		ROLLBACK TRANSACTION;
	END;
 
END CATCH;
select * from @ErrorLog