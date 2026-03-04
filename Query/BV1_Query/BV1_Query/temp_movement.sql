use smsindonesia_sub_prd;
declare @areacode varchar(3) = 'sub'
declare @so_err varchar(max);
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

BEGIN TRY --INSERT INTO MOVEMENT
	BEGIN -- INSERT INTO TEMP RAW MOVEMENT
	INSERT INTO
	#TempRawMovement (purchase_order_code,salesman_code,purchase_type,customer_code,sales_point_code,area_code,	price_list_code,status,	approval_status,ayo_po_code,product_code,quantity,price)
SELECT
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
				r.product_code transaction_product_code,
				r.area_code
			FROM
				#TempRawMovement r 
				CROSS APPLY ( SELECT TOP 1 SiteInfo_DDMSiteId,SiteInfoDDMBatch	FROM dbo.SiteInfo WITH (NOLOCK)	WHERE RIGHT(SiteInfoDDMSiteDescription,	3) = 'SUB') ddm
		LEFT JOIN ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult m WITH (NOLOCK) ON
			CASE
				WHEN ISNULL(r.purchase_order_code,'') <> '' THEN r.purchase_order_code ELSE r.ayo_po_code
			END =
			CASE
				WHEN ISNULL(r.purchase_order_code,'') <> '' THEN m.transaction_code ELSE m.transaction_ayo_code
			END
		where
			m.area_code IS NULL 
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
		) tblMovementProduct
	END

	BEGIN --INSERT INTO MOVEMENT
		PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult'
		INSERT INTO ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult ([movement_product_list_id], [movement_product_list_moduserid], [movement_product_list_moddate], [movement_product_list_ddmsiteid], [movement_product_list_ddm_batch], [transaction_ayo_code], [transaction_code], [transaction_type], [transaction_product_code], [area_code])
		SELECT [movement_product_list_id], [movement_product_list_moduserid], [movement_product_list_moddate], [movement_product_list_ddmsiteid], [movement_product_list_ddm_batch], [transaction_ayo_code], [transaction_code], [transaction_type], [transaction_product_code], [area_code]
		FROM #TempMovementProductList

		PRINT 'INSERT INTO MovementProductList'
		INSERT INTO MovementProductList (MovementProductListId,MovementProductListModUserId,MovementProductListModDate,MovementProductListDDMSiteId,MovementProductListDDMBatch)
		SELECT movement_product_list_id,movement_product_list_moduserid,movement_product_list_moddate,movement_product_list_ddmsiteid,movement_product_list_ddm_batch
		FROM #TempMovementProductList

		INSERT INTO MovementProduct (MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch)
		SELECT MovementProductId,MovementProduct_ProductConversionRuleId,MovementProduct_MovementProductListId,MovementProductQuantity,MovementProductModUserId,MovementProductModDate,MovementProductDDMSiteId,MovementProductDDMBatch
		FROM #TempMovementProduct

		PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult ENDPOINT FROM'
		INSERT INTO [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult(MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch,TransactionCode,TransactionType,AreaCode,MovementEndpointTarget)
		SELECT 
		NEWID() MovementEndPointId,'O' AS MovementEndPointStockStatus,'C' AS MovementEndPointType,NULL AS MovementEndPoint_BusnOperationSiteId,po.PurchaseOrderOrder_CustomerId AS MovementEndPoint_CustomerId,
		NULL AS MovementEndPoint_EmployeeId,NULL AS MovementEndPoint_LocationId,NULL AS MovementEndPoint_JobFunctionId,NULL AS MovementEndPoint_PositionId,mp.MovementProduct_MovementProductListId AS MovementEndPoint_MovementProductListId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,GETDATE() AS MovementEndPointModDate,mp.MovementProductDDMSiteId AS MovementEndPointDDMSiteId,
		mp.MovementProductDDMBatch AS MovementEndPointDDMBatch, po.PurchaseOrderCode,'purchase_order',mp.areacode,'from'
		FROM PurchaseOrder po with (nolock)
		INNER JOIN  #TempMovementProduct mp ON po.PurchaseOrderId = mp.PurchaseOrderId

		PRINT 'INSERT INTO iSMSBV1_MovementEndPointResult ENDPOINT TO'
		INSERT INTO [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult(MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch,TransactionCode,TransactionType,AreaCode,MovementEndpointTarget)
		SELECT 
		NEWID() MovementEndPointId,'O' AS MovementEndPointStockStatus,'P' AS MovementEndPointType,NULL AS MovementEndPoint_BusnOperationSiteId,null AS MovementEndPoint_CustomerId,
		NULL AS MovementEndPoint_EmployeeId,Location.LocationID AS MovementEndPoint_LocationId,NULL AS MovementEndPoint_JobFunctionId,LocationPosition.LocationPosition_PositionId AS MovementEndPoint_PositionId,TRY_CAST(mp.MovementProduct_MovementProductListId AS uniqueidentifier) AS MovementEndPoint_MovementProductListId,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS MovementEndPointModUserId,GETDATE() AS MovementEndPointModDate,TRY_CAST(mp.MovementProductDDMSiteId AS uniqueidentifier) AS MovementEndPointDDMSiteId,
		mp.MovementProductDDMBatch AS MovementEndPointDDMBatch,po.PurchaseOrderCode ,'purchase_order',mp.areacode,'to'
		FROM PurchaseOrder po with (nolock)
		INNER JOIN  #TempMovementProduct mp ON po.PurchaseOrderId = mp.PurchaseOrderId
		INNER JOIN CustomerGeoTreeArea with (nolock) ON CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId = po.PurchaseOrderOrder_CustomerId
		INNER JOIN PositionGeoTreeArea with (nolock) ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId
		INNER JOIN LocationPosition with (nolock) ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = LocationPosition.LocationPosition_PositionId
		INNER JOIN Location with (nolock) ON Location.LocationId = LocationPosition.LocationPosition_LocationId
		INNER JOIN LocationType with (nolock) ON Location.Location_LocationTypeId = LocationType.LocationTypeId

		PRINT 'INSERT INTO TABLE MovementEndPoint'
		INSERT INTO MovementEndPoint (MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch)
		SELECT MovementEndPointId, MovementEndPointStockStatus, MovementEndPointType, MovementEndPoint_BusnOperationSiteId, MovementEndPoint_CustomerId, MovementEndPoint_EmployeeId,MovementEndPoint_LocationId, MovementEndPoint_JobFunctionId,MovementEndPoint_PositionId, MovementEndPoint_MovementProductListId, MovementEndPointModUserId, MovementEndPointModDate, MovementEndPointDDMSiteId, MovementEndPointDDMBatch
		FROM [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult m
		INNER JOIN PurchaseOrder po WITH (NOLOCK) ON po.PurchaseOrderCode  = m.TransactionCode AND m.TransactionType='purchase_order' --and m.area_code = @areacode
		INNER JOIN #TempRawMovement r ON r.purchase_order_code = po.PurchaseOrderCode 

		DECLARE @movement_number_master int
		DECLARE @movement_number_trans int
		SELECT @movement_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'MOVEMENT'
		SELECT @movement_number_trans=RIGHT(MAX(m.movementcode),7) from Movement m  WITH (ROWLOCK)
		IF(@movement_number_trans > @movement_number_master)
		BEGIN
			PRINT concat('UPDATE Movemetn COUNTER:',@movement_number_master,'-->',@movement_number_trans);
			UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@movement_number_trans WHERE CodeNumberCounterCode = 'MOVEMENT'
		END

		INSERT INTO movement (MovementId, MovementCode, MovementDescription,MovementDate, MovementReason, MovementStatus,Movement_CancellationReasonId,MovementLegalNumber, Movement_MovementTypeId,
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
			'E' AS MovementStatus,
			NULL AS Movement_CancellationReasonId,
			NULL AS MovementLegalNumber,
			'59008C85-8AEA-46BD-9BD6-F51D53EECB60' AS Movement_MovementTypeId,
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
			INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult mf on po.PurchaseOrderCode  = mf.TransactionCode AND mf.TransactionType ='purchase_order' AND mf.MovementEndPointTarget='from'
			INNER JOIN [ISMSINTDB_ID].dbo.iSMSBV1_MovementEndPointResult mt on po.PurchaseOrderCode  = mt.TransactionCode AND mt.TransactionType ='purchase_order' AND mt.MovementEndPointTarget='to'
		) AS MovementTemp
		CROSS APPLY (
			SELECT
			CodeNumberCounterCounter,
			CodeNumberCounterDigitCount
			FROM dbo.CodeNumberCounter c
			WITH (ROWLOCK)  where c.CodeNumberCounterCode='movement'
		) rx

		DECLARE @movement_number_master int
		DECLARE @movement_number_trans int
		SELECT @movement_number_master=CodeNumberCounterCounter FROM dbo.CodeNumberCounter WITH (ROWLOCK) WHERE CodeNumberCounterCode = 'MOVEMENT'
		SELECT @movement_number_trans=RIGHT(MAX(m.movementcode),7) from Movement m  WITH (ROWLOCK)
		IF(@movement_number_trans > @movement_number_master)
		BEGIN
			PRINT concat('UPDATE Movemetn COUNTER:',@movement_number_master,'-->',@movement_number_trans);
			UPDATE dbo.CodeNumberCounter WITH (ROWLOCK) SET CodeNumberCounterCounter=@movement_number_trans WHERE CodeNumberCounterCode = 'MOVEMENT'
		END
	END
	--SELECT * FROM #TempMovementProduct
END TRY
BEGIN CATCH
        -- Custom error message for the log table insert
    set @so_err = 'Error in PO Movement: ' + ERROR_MESSAGE();
    THROW 50000, @so_err, 1;
END CATCH
