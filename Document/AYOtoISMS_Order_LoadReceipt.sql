SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

--use SMSIndonesia_BES_PRD_UAT
--declare @areacode nvarchar(10) = 'SLSSUB'
declare @areacode nvarchar(10) = '$(AreaCode)'
DECLARE @batchid UNIQUEIDENTIFIER
DECLARE @result NVARCHAR(500)

DECLARE curbatchid CURSOR STATIC
FOR
SELECT DISTINCT AYO2ISMSInboundPayment.batchid
FROM 
	ISMSINTDB_ID.dbo.AYO2ISMSInboundPayment with(nolock) INNER JOIN 
	ISMSINTDB_ID.dbo.AYO2ISMSInboundInvoice with(nolock) on AYO2ISMSInboundPayment.invoice_number = AYO2ISMSInboundInvoice.invoice_number
WHERE AYO2ISMSInboundPayment.AreaCode = @areacode 
	and AYO2ISMSInboundPayment.Status = 'V' and convert(date,AYO2ISMSInboundPayment.createddate) >= convert(date,getdate()-7)
	and AYO2ISMSInboundInvoice.invoicecode is not null
	and AYO2ISMSInboundPayment.ReceiptCode IS NULL

OPEN curbatchid

FETCH NEXT FROM curbatchid INTO @batchid

WHILE @@fetch_status = 0
BEGIN
	RETRY: 
	BEGIN TRANSACTION
	BEGIN TRY		
		IF OBJECT_ID('tempdb..#tempReceiptCode') IS NOT NULL
			DROP TABLE #tempReceiptCode

		IF OBJECT_ID('tempdb..#tempReceipt') IS NOT NULL
			DROP TABLE #tempReceipt

		SELECT DISTINCT batchid
			,[ISMS Code]
			,AreaCode
			,SUM(PaymentAmount) PaymentAmount
			,payment_method
			,[Payment Reference]			
			,AyoStatus
			,STATUS			
			,MAX(created_at) created_at
			,MAX(Payment_DueDate) Payment_DueDate
		INTO [#tempReceipt]
		FROM ISMSINTDB_ID.dbo.AYO2ISMSInboundPayment
		WHERE (
				RIGHT(RTRIM(AYO2ISMSInboundPayment.AreaCode), 3) = (
					SELECT RIGHT(RTRIM(SiteInfoDDMSiteDescription), 3) AS Expr1
					FROM SiteInfo
					)
				)
			AND (AYO2ISMSInboundPayment.STATUS = 'V')
			AND (AYO2ISMSInboundPayment.batchid = @batchid)
			AND AyoStatus IN ('diproses','dibayar')
		GROUP BY batchid, [ISMS Code], AreaCode, payment_method, [Payment Reference], AyoStatus, STATUS--, created_at, Payment_DueDate			

		CREATE TABLE #tempReceiptCode (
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
				)

		BEGIN --[Generate Receipt]
			INSERT INTO #tempReceiptCode
			EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = N'RECEIPT'
				,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'

			SET @OrigValueWithPadding = ''

			SELECT @OrigValue = CodeNumberCounterCounter
				,@Length = CodeNumberCounterDigitCount
			FROM #tempReceiptCode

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
			DECLARE @receiptCode NVARCHAR(24) = LTRIM(RTRIM(@DDMSiteAutoCodePrefix)) + LTRIM(RTRIM(@OrigValueWithPadding))
			INSERT INTO receipt (
				ReceiptId
				,ReceiptCode
				,ReceiptDescription
				,ReceiptDate
				,ReceiptState
				,ReceiptAmountDocCur
				,ReceiptDocument_CurrencyId
				,ReceiptAmountBasCur
				,ReceiptBase_CurrencyId
				,ReceiptAmountSbsCur
				,ReceiptSndBase_CurrencyId
				,ReceiptOutstandingAmountDocCur
				,Receipt_ReceiptTypeId
				,Receipt_BusnOperationSiteId
				,Receipt_CustomerId
				,Receipt_PaymentFormId
				,Receipt_CancellationReasonId
				,Receipt_BankId
				,Receipt_BankBranchId
				,ReceiptDueDate
				,ReceiptBankAccount
				,ReceiptReferenceNumber
				,ReceiptLegalNumber
				,ReceiptPosted
				,ReceiptPrinted
				,Receipt_ReconciliationItemId
				,ReceiptModUserId
				,ReceiptModDate
				,ReceiptDDMSiteId
				,ReceiptDDMBatch
				,ReceiptConfirmationNumber
				,Receipt_VisitId
				,ReceiptCashLimitApprovalCode
				,ReceiptCashLimitDifference
				,ReceiptCollection
				) 		
			SELECT @batchid AS ReceiptId
				,@receiptCode AS ReceiptCode
				,'AYO' AS ReceiptDescription
				,CASE WHEN [#tempReceipt].[Payment Reference] IN ('CITA','MITA') THEN [#tempReceipt].Payment_DueDate ELSE [#tempReceipt].created_at END AS ReceiptDate
				,CASE 
					WHEN [#tempReceipt].[Payment Reference] IN ('CITA','MITA') THEN 'I' 
					WHEN [#tempReceipt].[Payment Reference] = 'ayo collection' AND [#tempReceipt].Payment_DueDate IS NOT NULL THEN 'I'
					ELSE 'O' END AS ReceiptState
				,[#tempReceipt].PaymentAmount AS ReceiptAmountDocCur
				,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS ReceiptDocument_CurrencyId
				,[#tempReceipt].PaymentAmount AS ReceiptAmountBasCur
				,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS ReceiptBase_CurrencyId
				,[#tempReceipt].PaymentAmount AS ReceiptAmountSbsCur
				,'512D0796-EBB6-47A9-9C21-B58DD22E7041' AS ReceiptSndBase_CurrencyId
				,[#tempReceipt].PaymentAmount AS ReceiptOutstandingAmountDocCur
				,'4FAB9D63-E46B-4E90-B833-430B895C8178' AS Receipt_ReceiptTypeId
				,Position.PositionOwner_BusnOperationSiteId AS Receipt_BusnOperationSiteId
				,Customer.CustomerId AS Receipt_CustomerId
				,paymentForm.PaymentFormId AS Receipt_PaymentFormId
				,NULL AS Receipt_CancellationReasonId
				,NULL AS Receipt_BankId
				,NULL AS Receipt_BankBranchId
				,NULL AS ReceiptDueDate
				,'' AS ReceiptBankAccount
				,[Payment Reference] AS ReceiptReferenceNumber
				,'AYORCP' + rtrim(Position.PositionCode) AS ReceiptLegalNumber
				,0 AS ReceiptPosted
				,0 AS ReceiptPrinted
				,NULL AS Receipt_ReconciliationItemId
				,'EA8DA450-4564-4359-9D08-DCDB3591AD16' AS ReceiptModUserId
				,getdate() AS ReceiptModDate
				,@currDDMSite AS ReceiptDDMSiteId
				,@currDDMBatch AS ReceiptDDMBatch
				,NULL AS ReceiptConfirmationNumber
				,NULL AS Receipt_VisitId
				,'' AS ReceiptCashLimitApprovalCode
				,0 AS ReceiptCashLimitDifference
				,case when [#tempReceipt].[Payment Reference] = 'ayo collection' then 1 else 0 end  AS ReceiptCollection
			FROM [#tempReceipt]
			INNER JOIN Customer ON Customer.CustomerCode = [#tempReceipt].[ISMS Code]
			INNER JOIN CustomerGeoTreeArea ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
			INNER JOIN PositionGeoTreeArea ON CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId = PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId
			INNER JOIN Position ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId
			INNER JOIN paymentForm ON paymentForm.PaymentFormCode = [#tempReceipt].payment_method
			WHERE CustomerGeoTreeArea_GeoTreeId = 'EBCFD9D8-F9D0-4677-B101-FE1C43F4E78E' -- salestree only			
			
			TRUNCATE TABLE #tempReceiptCode

			DECLARE @CodeNumberCounterCode NVARCHAR(24) = (
					SELECT DISTINCT TOP 1 ReceiptLegalNumber
					FROM Receipt
					WHERE receiptcode = @receiptCode
					)
					
			IF NOT EXISTS (
					SELECT 'a'
					FROM codenumbercounter
					WHERE codenumbercountercode = @CodeNumberCounterCode
					)
			BEGIN
				EXEC [CreateCodeNumberCounter] @CodeNumberCounterCode = @CodeNumberCounterCode
					,@CodeNumberCounterCounter = 0
					,@CodeNumberCounterDigitCode = 7
					,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'
			END

			INSERT INTO #tempReceiptCode
			EXEC ReadCodeNumberCounterAndUpdate @CodeNumberCounterCode = @CodeNumberCounterCode
				,@CodeNumberCounterModUserId = 'EA8DA450-4564-4359-9D08-DCDB3591AD16'

			SET @OrigValueWithPadding = ''

			SELECT @OrigValue = CodeNumberCounterCounter
				,@Length = 6
			FROM #tempReceiptCode

			IF (LEN(@OrigValue) >= @Length)
			BEGIN
				SET @OrigValueWithPadding = CAST((@OrigValue) AS VARCHAR)
			END
			ELSE
			BEGIN
				SET @OrigValueWithPadding = REPLICATE('0', @Length - LEN(@OrigValue)) + CAST((@OrigValue) AS VARCHAR)
			END

			UPDATE Receipt
			SET ReceiptLegalNumber = 'A' + RTRIM(position.positioncode) + '-' + LTRIM(RTRIM(@OrigValueWithPadding))
			FROM Receipt
			INNER JOIN CustomerGeoTreeArea ON Receipt.Receipt_CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId
			INNER JOIN PositionGeoTreeArea
			INNER JOIN Position ON PositionGeoTreeArea.PositionGeoTreeArea_PositionId = Position.PositionId ON PositionGeoTreeArea.PositionGeoTreeArea_GeoTreeAreaId = CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId 
			WHERE receiptcode = @receiptCode
			
			UPDATE ismsintdb_id.dbo.AYO2ISMSInboundPayment
			SET 
				ReceiptCode = @receiptCode,
				ModifiedDate = GETDATE(), 
				[Status] = CASE WHEN [Payment Reference] = 'ayo collection' THEN 'S' ELSE [Status] END
			WHERE right(rtrim(areacode), 3) = (
					SELECT right(rtrim(SiteInfoDDMSiteDescription), 3)
					FROM siteinfo
					)
				AND batchid = @batchid
		END --[Generate Receipt]

		BEGIN --[assign to journey]
			UPDATE receipt
			SET Receipt_VisitId = Visit.VisitId
			FROM dbo.Visit
			INNER JOIN dbo.Journey ON dbo.Visit.Visit_JourneyId = dbo.Journey.JourneyId
				AND journeystatus IN (
					'O'
					,'S'
					)
			INNER JOIN Receipt ON Receipt.Receipt_CustomerId = Visit.Visit_CustomerId
				AND convert(DATE, Receipt.ReceiptDate) = convert(DATE, Journey.JourneyPlannedStartDateTime)				
			WHERE Receipt.ReceiptId = @batchid
				AND visitstatus NOT IN ('C') 
				and ReceiptReferenceNumber NOT IN ('CITA','MITA')
				and ReceiptCollection = 0

			IF @@rowcount > 0
				UPDATE receipt
				SET Receipt_ReceiptTypeId = '3FAC42AF-5ABF-4D60-9BC2-EB58B8712B7A'
				WHERE Receipt.ReceiptId = @batchid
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
			,'[AYOtoISMS_Order_LoadReceipt]'
			,'I'
			,'receipt creation process completed'
			,getdate()
			)
			
		COMMIT TRANSACTION

	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION
		IF ERROR_NUMBER() = 1205
		BEGIN
			WAITFOR DELAY '00:00:00.05'
			GOTO RETRY
		END

		SET @result = 'Execution error on AYOtoISMS_Order_LoadReceipt line ' + CAST(ERROR_LINE() AS VARCHAR(50)) + ' : ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()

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
			,'[AYOtoISMS_Order_LoadReceipt]'
			,'E'
			,@result
			,getdate()
			)

	END CATCH

	FETCH NEXT FROM curbatchid INTO @batchid
END

CLOSE curbatchid
DEALLOCATE curbatchid
