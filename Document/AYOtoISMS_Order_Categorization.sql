USE ISMSINTDB_ID --declare @batchid uniqueidentifier = 'D21F0849-8B27-4399-AAC6-E6B627FE196E'

SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

DECLARE @batchid UNIQUEIDENTIFIER = '$(BatchId)'

declare @Tries int = 0

--declare @batchid uniqueidentifier = 'F4EB3CA5-D912-46D4-B76B-FB1812D8212D'
DECLARE @result NVARCHAR(500)
	,@targetarea NVARCHAR(25)
	,@isCancellation BIT


declare @AYO2ISMSInboundCreditNote as TABLE (
	[batchid] [uniqueidentifier] NULL,
	[lineid] [uniqueidentifier] NULL,
	[ProductReturnID] [nvarchar](25) NULL,
	[CreditNoteCode] [nvarchar](25) NULL,
	[ISMS Code] [nvarchar](25) NULL,
	[AreaCode] [nvarchar](24) NULL,
	[created_at] [datetime] NULL,
	[ProductReturn_PickUpDate] [datetime] NULL,
	[product_return_code] [nvarchar](25) NULL,
	[ReturnType] [nvarchar](3) NULL,
	[amount] [int] NULL,
	[Price] [decimal](9, 0) NULL,
	[total_price] [decimal](9, 0) NULL,
	[AyoStatus] [nvarchar](24) NULL,
	[Status] [nvarchar](1) NULL,
	[createddate] [datetime] NULL,
	[modifieddate] [datetime] NULL,
	[filename] [nvarchar](255) NULL
) 


declare @AYO2ISMSInboundInvoice as TABLE (
	[batchid] [uniqueidentifier] NULL,
	[lineid] [uniqueidentifier] NOT NULL,
	[id] [nvarchar](25) NULL,
	[InvoiceCode] [nvarchar](25) NULL,
	[ISMS Code] [nvarchar](25) NULL,
	[AreaCode] [nvarchar](24) NULL,
	[SalesOrder_StockBookingID] [nvarchar](64) NULL,
	[invoice_number] [nvarchar](191) NULL,
	[created_at] [datetime] NULL,
	[Delivery_date] [datetime] NULL,
	[product_sub_family_code] [nvarchar](25) NULL,
	[product_code] [nvarchar](25) NULL,
	[amount] [decimal](17, 1) NULL,
	[Price] [decimal](17, 1) NULL,
	[total_price] [decimal](17, 1) NULL,
	[ProductReturnID] [nvarchar](25) NULL,
	[Productreturnamountallocated] [decimal](17, 1) NULL,
	[AyoStatus] [nvarchar](24) NULL,
	[Status] [nvarchar](1) NULL,
	[createddate] [datetime] NULL,
	[modifieddate] [datetime] NULL,
	[filename] [nvarchar](255) NULL,
	[Order_BookingID] [nvarchar](64) NULL,
	[due_date] [datetime] NULL,
	[total_vat] [decimal](17, 1) NULL,
	[FACode] [nvarchar](24) NULL,
	[SORef] [nvarchar](16) NULL,
	PDFSent bit
) 

declare @AYO2ISMSInboundPayment as TABLE (
	[batchid] [uniqueidentifier] NULL,
	[lineid] [uniqueidentifier] NULL,
	[id] [nvarchar](25) NULL,
	[ReceiptCode] [nvarchar](25) NULL,
	[created_at] [datetime] NULL,
	[ISMS Code] [nvarchar](25) NULL,
	[AreaCode] [nvarchar](24) NULL,
	[PaymentAmount] [decimal](9, 0) NULL,
	[payment_method] [nvarchar](50) NULL,
	[Payment Reference] [nvarchar](50) NULL,
	[invoice_number] [nvarchar](64) NULL,
	[AyoStatus] [nvarchar](24) NULL,
	[Status] [nvarchar](1) NULL,
	[createddate] [datetime] NULL,
	[modifieddate] [datetime] NULL,
	[filename] [nvarchar](255) NULL,
	[Payment_DueDate] [datetime] NULL
)
 

BEGIN
	SET @targetarea = ''
	SET @isCancellation = 0

	DECLARE @ProcessDate DATETIME = getdate()
		,@payloadHeader NVARCHAR(max)
		,@payloadPayload NVARCHAR(max)
		,@lineid UNIQUEIDENTIFIER
		,@filename NVARCHAR(255)

	DECLARE @idIdx INT
		,@ISMS_CodeIdx INT
		,@invoice_numberIdx INT
		,@order_productsIdx INT
		,@statusIdx INT
		,@created_atIdx INT
		,@updated_atIdx INT
		,@payment_methodIdx INT
		,@Payment_ReferenceIdx INT
		,@Delivery_dateIdx INT
		,@ProductReturn_PickUpDateIdx INT
		,@PaymentAmountIdx INT
		,@ProductReturnIDIdx INT
		,@ProductreturnamountallocatedIdx INT
		,@SalesordertypeIdx INT
		,@Payment_DueDateIdx INT
		,@Order_BookingIDIdx INT
		,@jsonPayload NVARCHAR(max)
		,@parent_id INT
		,@object_id INT
		,@valuetype VARCHAR(10)
		,@SORefIdx INT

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
		,'[AYOtoISMS_Order_Categorization]'
		,'I'
		,'Initializing categorization process'
		,getdate()
		)

	RETRY:
	BEGIN TRANSACTION
	BEGIN TRY
		
		SELECT @payloadHeader = replace(payload, '"', '')
			,@filename = filename
		FROM AYO2ISMSInboundRaw
		WHERE batchid = @batchid
			AND type = 'Header'

		SELECT @idIdx = max(CASE 
					WHEN item LIKE 'id'
						THEN Idx
					END)
			,@ISMS_CodeIdx = max(CASE 
					WHEN item LIKE 'ISMS Code'
						THEN Idx
					END)
			,@invoice_numberIdx = max(CASE 
					WHEN item LIKE 'invoice_number'
						THEN Idx
					END)
			,@order_productsIdx = max(CASE 
					WHEN item LIKE 'order_products'
						THEN Idx
					END)
			,@statusIdx = max(CASE 
					WHEN item LIKE 'status'
						THEN Idx
					END)
			,@created_atIdx = max(CASE 
					WHEN item LIKE 'created_at'
						THEN Idx
					END)
			,@updated_atIdx = max(CASE 
					WHEN item LIKE 'updated_at'
						THEN Idx
					END)
			,@payment_methodIdx = max(CASE 
					WHEN item LIKE 'payment_method'
						THEN Idx
					END)
			,@Payment_ReferenceIdx = max(CASE 
					WHEN item LIKE 'Payment Reference'
						THEN Idx
					END)
			,@Delivery_dateIdx = max(CASE 
					WHEN item LIKE 'Delivery_date'
						THEN Idx
					END)
			,@ProductReturn_PickUpDateIdx = max(CASE 
					WHEN item LIKE 'ProductReturn_PickUpDate'
						THEN Idx
					END)
			,@PaymentAmountIdx = max(CASE 
					WHEN item LIKE 'PaymentAmount'
						THEN Idx
					END)
			,@ProductReturnIDIdx = max(CASE 
					WHEN item LIKE 'ProductReturnID'
						THEN Idx
					END)
			,@ProductreturnamountallocatedIdx = max(CASE 
					WHEN item LIKE 'Productreturnamountallocated'
						THEN Idx
					END)
			,@SalesordertypeIdx = max(CASE 
					WHEN item LIKE 'Salesordertype'
						THEN Idx
					END)
			,@Payment_DueDateIdx = max(CASE 
					WHEN item LIKE 'due_date'
						THEN Idx
					END)
			,@Order_BookingIDIdx = max(CASE 
					WHEN item LIKE 'wms_booking_id'
						THEN Idx
					END)
			,@SORefIdx = max(CASE 
					WHEN item LIKE 'SalesOrderReferenceNumber'
						THEN Idx
					END)
		FROM (
			SELECT ROW_NUMBER() OVER (
					ORDER BY (
							SELECT NULL
							)
					) AS Idx
				,Item
			FROM Users.dbo.SplitStrings_XML(@payloadHeader, ';')
			) tbla

		BEGIN --[process Invoice and receipt]
			DECLARE curInvRcp CURSOR STATIC
			FOR
			SELECT lineid
				,replace(payload, '"', '')
			FROM AYO2ISMSInboundRaw
			WHERE batchid = @batchid
				AND STATUS IN ('N','R')
				AND type = 'Invoice'

			OPEN curInvRcp

			FETCH NEXT
			FROM curInvRcp
			INTO @lineid
				,@payloadPayload

			WHILE @@fetch_status = 0
			BEGIN -- Invoice HEADER
				SELECT idx
					,item
				INTO #temp
				FROM (
					SELECT ROW_NUMBER() OVER (
							ORDER BY GETDATE()
							) AS Idx
						,Item
					FROM Users.dbo.SplitStrings_XML(@payloadPayload, ';')
					) tbla

				SELECT @lineid lineid
					,(
						SELECT item
						FROM #temp
						WHERE idx = @idIdx
						) id
					,(
						SELECT item
						FROM #temp
						WHERE idx = @ISMS_CodeIdx
						) [ISMS Code]
					,NULL SalesOrder_StockBookingID
					,(
						SELECT item
						FROM #temp
						WHERE idx = @invoice_numberIdx
						) invoice_number
					,(
						SELECT item
						FROM #temp
						WHERE idx = @created_atIdx
						) created_at
					,(
						SELECT item
						FROM #temp
						WHERE idx = @Delivery_dateIdx
						) Delivery_date
					,(
						SELECT item
						FROM #temp
						WHERE idx = @ProductReturnIDIdx
						) ProductReturnID
					,(
						SELECT item
						FROM #temp
						WHERE idx = @Productreturnamountallocatedidx
						) Productreturnamountallocated
					,(
						SELECT item
						FROM #temp
						WHERE idx = @Statusidx
						) AyoStatus
					,(
						SELECT item
						FROM #temp
						WHERE idx = @Order_BookingIDIdx
						) Order_BookingID
					,(
						SELECT item
						FROM #temp
						WHERE idx = @Payment_DueDateIdx
						) due_date
					,(
						SELECT item
						FROM #temp
						WHERE idx = @SORefIdx
						) SORef
				INTO #tempheader

				--InvoiceLine
				SELECT @jsonPayload = replace(item, '""', '"')
				FROM (
					SELECT ROW_NUMBER() OVER (
							ORDER BY GETDATE()
							) AS Idx
						,Item
					FROM Users.dbo.SplitStrings_XML((
								SELECT TOP 1 payload
								FROM AYO2ISMSInboundRaw
								WHERE lineid = @lineid
								), ';')
					) tbla
				WHERE idx = @order_productsIdx

				SELECT element_id
					,sequenceNo
					,parent_ID
					,Object_ID
					,NAME
					,StringValue
					,ValueType
				INTO #tempRawline
				FROM Users.dbo.[parseJSON](@jsonPayload)
				WHERE ValueType IN (
						'string'
						,'int'
						,'array'
						,'object'
						,'real'
						)
				ORDER BY parent_ID

				CREATE TABLE #tempRawSublineSO (
					element_id INT
					,sequenceNo INT
					,parent_ID INT
					,Object_ID INT
					,NAME NVARCHAR(200)
					,StringValue NVARCHAR(200)
					,ValueType VARCHAR(20)
					)

				CREATE TABLE #tempRawlineSO (
					element_id INT
					,sequenceNo INT
					,parent_ID INT
					,Object_ID INT
					,NAME NVARCHAR(200)
					,StringValue NVARCHAR(200)
					,ValueType VARCHAR(20)
					)

				--declare @parent_id nvarchar(20), 
				--@object_id nvarchar(20), 
				--@valuetype nvarchar(20) 
				DECLARE curInvLine CURSOR STATIC
				FOR
				SELECT parent_id
					,object_id
					,valuetype
				FROM #tempRawLine WITH (NOLOCK)
				WHERE valuetype = 'Array'
					AND parent_id IS NOT NULL

				OPEN curInvLine

				FETCH NEXT
				FROM curInvLine
				INTO @parent_id
					,@object_id
					,@valuetype

				WHILE @@FETCH_STATUS = 0
				BEGIN
					INSERT INTO #tempRawlineSO
					SELECT element_id
						,sequenceNo
						,parent_ID
						,Object_ID
						,NAME
						,StringValue
						,ValueType
					FROM #tempRawLine
					WHERE parent_id IN (@parent_id)

					INSERT INTO #tempRawSublineSO
					SELECT element_id
						,sequenceNo
						,@object_id AS Parent_ID
						,Parent_ID AS Object_ID
						,NAME
						,StringValue
						,ValueType
					FROM #tempRawLine
					WHERE parent_id IN (
							SELECT Object_ID
							FROM #tempRawLine
							WHERE parent_id IN (@object_id)
							)

					FETCH NEXT
					FROM curInvLine
					INTO @parent_id
						,@object_id
						,@valuetype
				END

				CLOSE curInvLine

				DEALLOCATE curInvLine

				SELECT product_sub_family_code
					,Code AS product_code
					,amount
					,price
					,convert(decimal(17,1), price) * convert(decimal(17,1), amount) AS total_price
					,total_vat
				INTO #templine
				FROM (
					--subLine
					SELECT Parent_Id
						,max(CASE 
								WHEN NAME = 'Code'
									THEN convert(VARCHAR(50), StringValue)
								ELSE ''
								END) AS Code
						,max(CASE 
								WHEN NAME = 'amount'
									THEN convert(VARCHAR(50), StringValue)
								ELSE ''
								END) AS amount
					FROM #tempRawSublineSO
					WHERE ValueType = 'string'
						OR ValueType = 'int'
					GROUP BY object_id
						,Parent_Id
					) subline
				INNER JOIN (
					--line
					SELECT max(CASE 
								WHEN ValueType = 'array'
									THEN convert(VARCHAR(50), StringValue)
								ELSE ''
								END) AS Object_Id
						,max(CASE 
								WHEN NAME = 'product_sub_family_code'
									THEN convert(VARCHAR(50), StringValue)
								ELSE ''
								END) AS product_sub_family_code
						,max(CASE 
								WHEN NAME = 'price'
									THEN convert(VARCHAR(50), StringValue)
								ELSE ''
								END) AS price
						,max(CASE 
								WHEN NAME = 'total_vat'
									THEN convert(VARCHAR(50), StringValue)
								ELSE ''
								END) AS total_vat
					FROM #tempRawlineSO
					WHERE #tempRawlineSO.ValueType IN (
							'string'
							,'int'
							,'array'
							,'real'
							)
					GROUP BY #tempRawlineSO.parent_ID --This Selects Invoice
					) line ON subline.parent_id = line.object_id

				if object_id('tempdb..#splitVAT') is not null drop table #splitVAT
				select product_code, convert(numeric(17,1), #templine.total_vat) /  tblb.qty as total_vat  
				into #splitVAT
				from (
					select #tempRawSublineSO.StringValue MaterialCode, tbla.qty from #tempRawSublineSO inner join (
						select parent_ID, count(*) jml, sum(convert(int,stringvalue)) qty from #tempRawSublineSO
						where [NAME] = 'amount'
						group by parent_ID 
						having count(*) > 1
					) tbla on #tempRawSublineSO.parent_ID = tbla.parent_ID
					where [NAME] = 'code'
				) tblb inner join #templine on MaterialCode = product_code 

				update a set total_vat = b.total_vat * a.amount from #templine a inner join  #splitVAT b on a.product_code = b.product_code

				INSERT INTO @AYO2ISMSInboundInvoice (
					batchid
					,lineid
					,id
					,[ISMS Code]
					,SalesOrder_StockBookingID
					,invoice_number
					,created_at
					,Delivery_date
					,product_sub_family_code
					,product_code
					,amount
					,Price
					,total_price
					,ProductReturnID
					,Productreturnamountallocated
					,AyoStatus
					,STATUS
					,createddate
					,modifieddate
					,filename
					,Order_BookingID
					,due_date
					,total_vat
					,SORef
					)
				SELECT @batchid
					,newid() lineid
					,id
					,[ISMS Code]
					,SalesOrder_StockBookingID
					,invoice_number
					,created_at
					,Delivery_date
					,product_sub_family_code
					,product_code
					,amount
					,Price
					,total_price
					,ProductReturnID
					,Productreturnamountallocated
					,AyoStatus
					,'N'
					,getdate()
					,getdate()
					,@filename
					,Order_BookingID
					,due_date
					,total_vat
					,SORef
				FROM #tempheader
				CROSS JOIN #templine

				--This Selects Receipt
				INSERT INTO @AYO2ISMSInboundPayment (
					batchid
					,lineid
					,id
					,[ISMS Code]
					,PaymentAmount
					,payment_method
					,"Payment Reference"
					,invoice_number
					,AyoStatus
					,STATUS
					,createddate
					,modifieddate
					,created_at
					,filename
					,Payment_DueDate
					)
				SELECT @batchid
					,newid() lineid--@lineid lineid
					,(
						SELECT item
						FROM #temp
						WHERE idx = @idIdx
						) id
					,(
						SELECT item
						FROM #temp
						WHERE idx = @ISMS_CodeIdx
						) [ISMS Code]
					,(
						SELECT item
						FROM #temp
						WHERE idx = @PaymentAmountIdx
						) PaymentAmount
					,(
						SELECT item
						FROM #temp
						WHERE idx = @payment_methodIdx
						) payment_method
					,(
						SELECT item
						FROM #temp
						WHERE idx = @Payment_ReferenceIdx
						) [Payment Reference]
					,(
						SELECT item
						FROM #temp
						WHERE idx = @invoice_numberIdx
						) invoice_number
					,(
						SELECT item
						FROM #temp
						WHERE idx = @StatusIdx
						) AyoStatus
					,'N'
					,getdate()
					,getdate()
					,(
						SELECT item
						FROM #temp
						WHERE idx = @created_atIdx
						)
					,@filename
					,(
						SELECT item
						FROM #temp
						WHERE idx = @Payment_DueDateIdx
						) Payment_DueDate

				--Postexecute
				--update 
				--  AYO2ISMSInboundRaw with (rowlock) 
				--set 
				--  status = 'S' 
				--where 
				--  lineid = @lineid 
				DROP TABLE #temp

				DROP TABLE #tempheader

				DROP TABLE #templine

				DROP TABLE #tempRawLine

				DROP TABLE #tempRawSublineSO

				DROP TABLE #tempRawlineSO

				FETCH NEXT
				FROM curInvRcp
				INTO @lineid
					,@payloadPayload
			END

			CLOSE curInvRcp

			DEALLOCATE curInvRcp
		END --[process Invoice and receipt]

		BEGIN --[get target area for each customer]
			DECLARE @customercode AS NVARCHAR(4000) = (
					SELECT STUFF((
								SELECT DISTINCT TOP 100 ''''',''''' + [ISMS Code]
								FROM @AYO2ISMSInboundInvoice
								WHERE batchid = @batchid
								FOR XML PATH('')
								), 1, 3, '')
					)

			SET @customercode = (
					CASE 
						WHEN CHARINDEX(',', @customercode, len(@customercode) - 1) = 0
							THEN @customercode + ''''''
						ELSE @customercode
						END
					)

			DECLARE @script NVARCHAR(max) = 
				'
			select      Customer.CustomerCode, GeoTreeArea_3.GeoTreeAreaCode
			FROM            SMSIndonesia_ID_PRD.dbo.Customer INNER JOIN
							SMSIndonesia_ID_PRD.dbo.CustomerGeoTreeArea ON Customer.CustomerId = CustomerGeoTreeArea.CustomerGeoTreeArea_CustomerId INNER JOIN
							SMSIndonesia_ID_PRD.dbo.GeoTreeArea ON CustomerGeoTreeArea.CustomerGeoTreeArea_GeoTreeAreaId = GeoTreeArea.GeoTreeAreaId INNER JOIN
							SMSIndonesia_ID_PRD.dbo.GeoTreeArea AS GeoTreeArea_1 ON GeoTreeArea.GeoTreeArea_GeoTreeAreaId = GeoTreeArea_1.GeoTreeAreaId INNER JOIN
							SMSIndonesia_ID_PRD.dbo.GeoTreeArea AS GeoTreeArea_2 ON GeoTreeArea_1.GeoTreeArea_GeoTreeAreaId = GeoTreeArea_2.GeoTreeAreaId INNER JOIN
							SMSIndonesia_ID_PRD.dbo.GeoTreeArea AS GeoTreeArea_3 ON GeoTreeArea_2.GeoTreeArea_GeoTreeAreaId = GeoTreeArea_3.GeoTreeAreaId INNER JOIN
							SMSIndonesia_ID_PRD.dbo.GeoTree ON GeoTreeArea_3.GeoTreeArea_GeoTreeId = GeoTree.GeoTreeId and GeoTree.geotreecode = ''''SALESTREE''''
			WHERE  customercode in (' 
				+ @customercode + ') ;'

			IF @@servername = 'PMIIDSUBDEV42\DEV2012'
			BEGIN				
				set @script = replace(@script,'SMSIndonesia_ID_PRD.dbo', 'SMSIndonesia_SUB_PRD.dbo')
				SET @script = 'SELECT * FROM OPENQUERY([PMIIDSUBDEV42\DEV2012], ''' + @script + ''') '
			END			
			ELSE
				SET @script = 'SELECT * FROM OPENQUERY([hmssqlisms03prd.id.pmi], ''' + @script + ''') '
			

			IF OBJECT_ID('tempdb..#tempCust') is not null drop table #tempCust

			CREATE TABLE #tempCust (
				customercode NVARCHAR(24)
				,Geotreeareacode NVARCHAR(10)
				)

			INSERT INTO #tempCust
			EXEC (@script)

			UPDATE a
			SET AreaCode = Geotreeareacode
			FROM @AYO2ISMSInboundCreditNote a
			INNER JOIN #tempCust ON [ISMS Code] = CustomerCode
				AND batchid = @batchid

			UPDATE a
			SET AreaCode = Geotreeareacode
			FROM @AYO2ISMSInboundInvoice a
			INNER JOIN #tempCust ON [ISMS Code] = CustomerCode
				AND batchid = @batchid

			UPDATE a
			SET AreaCode = Geotreeareacode
			FROM @AYO2ISMSInboundPayment a
			INNER JOIN #tempCust ON [ISMS Code] = CustomerCode
				AND batchid = @batchid

			SELECT @targetarea = Geotreeareacode
			FROM @AYO2ISMSInboundPayment
			INNER JOIN #tempCust ON [ISMS Code] = CustomerCode
				AND batchid = @batchid
		END --[get target area for each customer] 

		BEGIN --[process Invoice and receipt Cancellation]
			UPDATE a 
			SET a.invoicecode = x.invoicecode
			FROM @AYO2ISMSInboundInvoice a INNER JOIN
			(
				SELECT DISTINCT b.invoicecode,b.id
				FROM AYO2ISMSInboundInvoice b with(nolock) 
				WHERE b.STATUS = 'S' AND b.ayostatus = 'diproses' and b.InvoiceCode IS NOT NULL 
			) x on a.id = x.id
			where a.batchid = @batchid and a.STATUS IN ('N','V') and a.ayostatus in ('cancelled','pesanan-dibatalkan')
			
			UPDATE a
			SET a.ReceiptCode = x.receiptcode
			FROM @AYO2ISMSInboundPayment a INNER JOIN 
			(
				SELECT DISTINCT b.ReceiptCode, b.id
				FROM AYO2ISMSInboundPayment b with(nolock)
				WHERE b.ReceiptCode IS NOT NULL AND b.STATUS = 'S' AND b.ayostatus = 'diproses' 
			) x ON a.id = x.id
			WHERE a.STATUS IN ('N','V')	AND a.ayostatus in ('cancelled','pesanan-dibatalkan') AND a.batchid = @batchid
			
		END --[process Invoice and receipt Cancellation]

		BEGIN --[process CN]
			DECLARE curCN CURSOR STATIC
			FOR
			SELECT lineid
				,replace(payload, '"', '')
			FROM AYO2ISMSInboundRaw
			WHERE batchid = @batchid
				AND STATUS = 'N'
				AND type = 'CreditNote'

			OPEN curCN

			FETCH NEXT
			FROM curCN
			INTO @lineid
				,@payloadPayload

			WHILE @@fetch_status = 0
			BEGIN -- CN HEADER
				SELECT idx
					,item
				INTO #tempCN
				FROM (
					SELECT ROW_NUMBER() OVER (
							ORDER BY GETDATE()
							) AS Idx
						,Item
					FROM Users.dbo.SplitStrings_XML(@payloadPayload, ';')
					) tbla

				SELECT @lineid lineid
					,(
						SELECT item
						FROM #tempCN
						WHERE idx = @ProductReturnIDIdx
						) ProductReturnID
					,(
						SELECT item
						FROM #tempCN
						WHERE idx = @ISMS_CodeIdx
						) [ISMS Code]
					,(
						SELECT item
						FROM #tempCN
						WHERE idx = @created_atIdx
						) created_at
					,(
						SELECT item
						FROM #tempCN
						WHERE idx = @ProductReturn_PickUpDateIdx
						) ProductReturn_PickUpDate
					,(
						SELECT item
						FROM #tempCN
						WHERE idx = @StatusIdx
						) AyoStatus
				INTO #tempheaderCN

				--CN Line
				SELECT @jsonPayload = replace(item, '""', '"')
				FROM (
					SELECT ROW_NUMBER() OVER (
							ORDER BY GETDATE()
							) AS Idx
						,Item
					FROM Users.dbo.SplitStrings_XML((
								SELECT TOP 1 payload
								FROM AYO2ISMSInboundRaw
								WHERE lineid = @lineid
								), ';')
					) tbla
				WHERE idx = @order_productsIdx

				SELECT max(CASE 
							WHEN NAME = 'product_return_code'
								THEN convert(VARCHAR(50), StringValue)
							ELSE ''
							END) AS product_return_code
					,max(CASE 
							WHEN NAME = 'ReturnType'
								THEN convert(VARCHAR(50), StringValue)
							ELSE ''
							END) AS ReturnType
					,max(CASE 
							WHEN NAME = 'amount'
								THEN convert(VARCHAR(50), StringValue)
							ELSE ''
							END) AS amount
					,max(CASE 
							WHEN NAME = 'price'
								THEN convert(VARCHAR(50), StringValue)
							ELSE ''
							END) AS price
					,max(CASE 
							WHEN NAME = 'total_price'
								THEN convert(VARCHAR(50), StringValue)
							ELSE ''
							END) AS total_price
				INTO #templineCN
				FROM Users.dbo.[parseJSON](@jsonPayload)
				WHERE ValueType = 'string'
					OR ValueType = 'int'
					or ValueType = 'real'
				GROUP BY parent_ID --This Selects CN

				INSERT INTO @AYO2ISMSInboundCreditNote (
					batchid
					,lineid
					,ProductReturnID
					,[ISMS Code]
					,created_at
					,ProductReturn_PickUpDate
					,product_return_code
					,ReturnType
					,amount
					,Price
					,total_price
					,STATUS
					,AyoStatus
					,CreatedDate
					,ModifiedDate
					,filename
					)
				SELECT @batchid
					,newid() lineid
					,ProductReturnID
					,[ISMS Code]
					,created_at
					,ProductReturn_PickUpDate
					,product_return_code
					,ReturnType
					,amount
					,Price
					,total_price
					,'N'
					,AyoStatus
					,getdate()
					,getdate()
					,@filename
				FROM #tempheaderCN
				CROSS JOIN #templineCN

				--Postexecute
				--update 
				--  AYO2ISMSInboundRaw with (rowlock) 
				--set 
				--  status = 'S' 
				--where 
				--  lineid = @lineid 
				DROP TABLE #tempCN

				DROP TABLE #tempheaderCN

				DROP TABLE #templineCN

				FETCH NEXT
				FROM curCN
				INTO @lineid
					,@payloadPayload
			END

			CLOSE curCN

			DEALLOCATE curCN
		END

		BEGIN --[process CN Cancellation]
			UPDATE a
			SET a.CreditNoteCode = x.creditnotecode
			FROM @AYO2ISMSInboundCreditNote a INNER JOIN 
			(
				SELECT DISTINCT b.CreditNoteCode, b.ProductReturnID
				FROM AYO2ISMSInboundCreditNote b with(nolock)
				WHERE b.STATUS = 'S' and b.ayostatus = 'created'
			) x ON a.productreturnid = x.productreturnid
			WHERE a.ayostatus in ('cancelled','pesanan-dibatalkan') AND a.batchid = @batchid
			
		END --[process CN Cancellation]

		BEGIN --[return transactions id]
			SELECT @isCancellation = CASE 
					WHEN ayostatus in ('cancelled','pesanan-dibatalkan')
						THEN 1
					ELSE 0
					END
			FROM @AYO2ISMSInboundInvoice
			WHERE batchid = @batchid

			SET @result = 'success'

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
				,'[AYOtoISMS_Order_Categorization]'
				,'I'
				,'categorization process completed'
				,getdate()
				)
		END --[return transactions id]

		BEGIN --[define isms productcode and facode]
			if object_id('tempdb..#FACode') is not null drop table #FACode
			select * into #FACode from ISMSINTDB_ID.dbo.SubFamilyFACode	order by ProductCreatedDate ASC		
			
			;WITH cteProductFA (lineid, product_code, SubFamilyCode, ProductSRCCode) AS
			(
				select distinct lineid, product_code, tblFA.SubFamilyCode, tblFA.ProductSRCCode from @AYO2ISMSInboundInvoice
				outer apply (
					select distinct SubFamilyCode, ProductSRCCode from #FACode where isDisabled=0 and 
						(product_code = SubFamilyCode OR product_code = ProductSRCCode)						
				) tblFA
				where batchid = @batchid
			)
			update a set FACode = cteProductFA.ProductSRCCode, product_code = cteProductFA.SubFamilyCode
			from @AYO2ISMSInboundInvoice a inner join cteProductFA on a.lineid = cteProductFA.lineid and a.product_code = cteProductFA.product_code

		END

		BEGIN -- convert memtable to temptable
			if object_id('tempdb..#AYO2ISMSInboundInvoice') is not null drop table #AYO2ISMSInboundInvoice
			if object_id('tempdb..#AYO2ISMSInboundPayment') is not null drop table #AYO2ISMSInboundPayment
			if object_id('tempdb..#AYO2ISMSInboundCreditNote') is not null drop table #AYO2ISMSInboundCreditNote

			select * into #AYO2ISMSInboundInvoice from @AYO2ISMSInboundInvoice
			select * into #AYO2ISMSInboundPayment from @AYO2ISMSInboundPayment
			select * into #AYO2ISMSInboundCreditNote from @AYO2ISMSInboundCreditNote
		END

		BEGIN --[re-define ProductCode Z1 Z2 based on HHSalesAble = 1, requirement AYO CITA MITA GSW on 220307 by Pak Eka Sulita]
						
			IF OBJECT_ID('tempdb..#ServerMapping') IS NOT NULL drop table #ServerMapping
			create table #ServerMapping (	
				ServerAlias varchar(50),
				DBName varchar(50),
				AreaCode varchar(3)
			)

			insert into #ServerMapping
			SELECT 'HMSSQLISMS01PRD.id.pmi' ServerAlias, name DBName, substring(name,14,3) AreaCode  FROM [HMSSQLISMS01PRD.id.pmi].master.sys.databases 
			where 
			name like 'SMSIndonesia_%_PRD%' AND name <> 'SMSIndonesia_ID_PRD' 
			AND is_read_only=0 AND is_in_standby=0 AND state_desc='ONLINE' AND
			substring(name,14,3) not in ('JK1','JK2','JK3','JK4','GSW','TNJ')
			UNION ALL
			SELECT 'HMSSQLISMS02PRD.id.pmi' ServerAlias, name DBName, substring(name,14,3) AreaCode FROM [HMSSQLISMS02PRD.id.pmi].master.sys.databases 
			where 
			name like 'SMSIndonesia_%_PRD%' AND name <> 'SMSIndonesia_ID_PRD' 
			AND is_read_only=0 AND is_in_standby=0 AND state_desc='ONLINE' AND
			substring(name,14,3) not in ('JK1','JK2','JK3','JK4','GSW','TNJ')
			UNION ALL
			SELECT 'HMSSQLISMS03PRD.id.pmi' ServerAlias, name DBName, substring(name,14,3) AreaCode FROM [HMSSQLISMS03PRD.id.pmi].master.sys.databases 
			where 
			name like 'SMSIndonesia_%_PRD%' AND name <> 'SMSIndonesia_ID_PRD' 
			AND is_read_only=0 AND is_in_standby=0 AND state_desc='ONLINE' AND
			substring(name,14,3) not in ('JK1','JK2','JK3','JK4','GSW','TNJ')
			UNION ALL
			SELECT 'HMSSQLISMS04PRD.id.pmi' ServerAlias, name DBName, substring(name,14,3) AreaCode FROM [HMSSQLISMS04PRD.id.pmi].master.sys.databases 
			where 
			name like 'SMSIndonesia_%_PRD%' AND name <> 'SMSIndonesia_ID_PRD' 
			AND is_read_only=0 AND is_in_standby=0 AND state_desc='ONLINE' AND
			substring(name,14,3) not in ('JK1','JK2','JK3','JK4','GSW','TNJ')

			--if @@servername = 'PMIIDSUBDEV42\DEV2012' update #ServerMapping set ServerAlias = 'PMIIDSUBDEV42\DEV2012', DBName = DBName + '_UAT'
			
			declare @query_z1z2 nvarchar(max)
			declare @ServerAlias nvarchar(50), @DBName nvarchar(100), @AreaCode nvarchar(3)
			
			declare cur_z1z2 cursor static for
			select distinct ServerAlias, DBName, #ServerMapping.AreaCode from @AYO2ISMSInboundInvoice a inner join #ServerMapping on RIGHT(RTRIM(a.AreaCode),3) = #ServerMapping.AreaCode 
			where BatchId = @batchid

			open cur_z1z2

			fetch next from cur_z1z2 into @ServerAlias, @DBName, @AreaCode
			
			while @@FETCH_STATUS = 0
			begin
				set @query_z1z2 = '
					update a 
						set product_code = LTRIM(RTRIM(Product.ProductCode))
					from 
						#AYO2ISMSInboundInvoice a inner join 
						ISMSINTDB_ID.dbo.SubFamilyFACode on a.FACode = SubFamilyFACode.ProductSRCCode inner join 
						['+@ServerAlias+'].'+@DBName+'.dbo.Product on SubFamilyFACode.SubFamilyCode = Product.ProductCode and Product.ProductHHSaleable = 1 inner join 
						['+@ServerAlias+'].'+@DBName+'.dbo.ProductLine ON Product.Product_ProductLineId = ProductLine.ProductLineId 
					where 
						product_code <> LTRIM(RTRIM(Product.ProductCode)) and 
						ProductLine.ProductLineCode NOT IN (''RRPCONS'',''RRPDEVACC'') and 
						BatchId = '''+convert(varchar(64),@batchid)+'''					
				'				
				exec(@query_z1z2)

				fetch next from cur_z1z2 into @ServerAlias, @DBName, @AreaCode
			end
			
			close cur_z1z2
			deallocate cur_z1z2

		END

		insert into AYO2ISMSInboundInvoice select * from #AYO2ISMSInboundInvoice
		insert into AYO2ISMSInboundPayment select * from #AYO2ISMSInboundPayment
		insert into AYO2ISMSInboundCreditNote select * from #AYO2ISMSInboundCreditNote
		
		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH		
		ROLLBACK TRANSACTION
		IF ERROR_NUMBER() = 1205 and @Tries < 3
		BEGIN
			WAITFOR DELAY '00:00:05'
			set @Tries = @Tries + 1
			GOTO RETRY
		END		

		SET @result = 'Execution error on AYOtoISMS_Order_Categorization : ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()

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
			,'[AYOtoISMS_Order_Categorization]'
			,'E'
			,@result
			,getdate()
			)
		
	END CATCH
END
