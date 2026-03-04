USE ISMSINTDB_ID

SET QUOTED_IDENTIFIER ON

--declare @filepath nvarchar(255)  =  'E:\SSISFiles\AYO2ISMS\Inbound_Transaction\SIT\order_JOG0042863_04032021151632.csv' --This is the parameter
DECLARE @filepath NVARCHAR(255) = '$(CSVFileName)' --This is the parameter
DECLARE @logfile NVARCHAR(255) = '$(LogFileName)' --This is the parameter
DECLARE @batchid UNIQUEIDENTIFIER
	,@result NVARCHAR(500)

BEGIN
	SET NOCOUNT ON

	CREATE TABLE #AYO2ISMSInboundRaw (payload NVARCHAR(max))

	SET @batchid = newid()

	DECLARE @ProcessDate DATETIME = getdate()
		,@payloadHeader NVARCHAR(max)
		,@payloadPayload NVARCHAR(max)
		,@lineid UNIQUEIDENTIFIER
		,@targetArea NVARCHAR(24)
		,@filename NVARCHAR(255) = (SELECT TOP 1 item FROM (SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS Idx,Item	FROM Users.dbo.SplitStrings_XML(@filepath, '\')) x	ORDER BY idx DESC)
		,@previousfilestatus NVARCHAR(2) = 'D'
		,@previousfileAyostatus NVARCHAR(25) = 'D'
		,@newfileAyostatus NVARCHAR(25) = 'diproses'

	INSERT INTO AYO2ISMSInboundLogs (batchid,filename,ModuleName,escalation,TEXT,DATETIME)
	VALUES (@batchid,@filename,'[SP_AYO2ISMS_BulkInsert]','I','Initializing bulk insert process',getdate())

	RETRY:
	BEGIN TRANSACTION
	BEGIN TRY
		--Check first if the file is already processed 
		-- Pengecekan untuk file-file yang perlu diretransmit dari AYO  (DONE)
		-- Jika file tersebut statusnya 'S', maka direject
		-- Jika file tersebut statusnya 'N', maka entry lama didelete terlebih dahulu baru file diproses
		-- Jika file tersebut statusnya 'R', maka bisa langsung masuk.
		EXEC ('BULK INSERT #AYO2ISMSInboundRaw FROM  ''' + @filepath + '''  WITH ( DATAFILETYPE = ''char'', ROWTERMINATOR = ''0x0A'')')

		--20220705 accommodate payload from AYO suddently change the status "baru" for new Order
		-- requested by wirawan saputro for workaround solution until fixed on ayo
		UPDATE #AYO2ISMSInboundRaw
		SET payload = replace(payload, '"baru"', '"diproses"')
		WHERE payload LIKE '%"baru"%'

		--select * from AYO2ISMSInboundInvoice
		--select @previousfileAyostatus =  ayoStatus from AYO2ISMSInboundInvoice    where AYO2ISMSInboundInvoice.filename = @filename and AYO2ISMSInboundInvoice.Status = 'S'
		SELECT @newfileAyostatus = 'cancelled'
		FROM #AYO2ISMSInboundRaw
		WHERE payload LIKE '%cancelled%'

		SELECT @previousfilestatus = STATUS
		FROM AYO2ISMSInboundInvoice
		WHERE filename = @filename	AND AyoStatus = @newfileAyostatus IF (@previousfilestatus IN ('V','S'))		
		BEGIN
			SET @result = 'Returned'

			INSERT INTO AYO2ISMSInboundLogs (batchid,filename,ModuleName,escalation,TEXT,DATETIME)
			VALUES (@batchid,@filename,'[SP_AYO2ISMS_BulkInsert]','W',@filename + ' :Bulk Insert process halted, file existed and already validated or processed',getdate()	)
			RETURN;
		END

		IF (@previousfilestatus = 'N')
		BEGIN
			DELETE AYO2ISMSInboundRaw
			WHERE filename = @filename

			DELETE AYO2ISMSInboundInvoice
			WHERE filename = @filename

			DELETE AYO2ISMSInboundPayment
			WHERE filename = @filename

			DELETE AYO2ISMSInboundCreditNote
			WHERE filename = @filename

			INSERT INTO AYO2ISMSInboundLogs (batchid,filename,ModuleName,escalation,TEXT,DATETIME)
			VALUES (@batchid,@filename,'[SP_AYO2ISMS_BulkInsert]','W',@filename + ' :Bulk Insert process continues, but file existed and not yet processed'	,getdate())
		END

		IF (@previousfilestatus IN ('D','R'	)AND len(@filepath) > 0	)
		BEGIN
			BEGIN --[Preconditioning]
				SELECT @payloadHeader = replace(payload, '"', '')
				FROM (
					SELECT ROW_NUMBER() OVER (
							ORDER BY (
									SELECT NULL
									)
							) AS rownum
						,payload
					FROM #AYO2ISMSInboundRaw
					) x
				WHERE rownum = 1

				--  delete #AYO2ISMSInboundRaw where replace(payload,'"','') = @payloadHeader
				--IdentifyDataType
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
					,@SORef nvarchar(16)

				SELECT @idIdx = max(CASE WHEN item LIKE 'id' THEN Idx END) ,
				@ISMS_CodeIdx = max(CASE WHEN item LIKE 'ISMS Code' THEN Idx END) ,
				@invoice_numberIdx = max(CASE WHEN item LIKE 'invoice_number' THEN Idx END) ,
				@order_productsIdx = max(CASE WHEN item LIKE 'order_products' THEN Idx END) ,
				@statusIdx = max(CASE WHEN item LIKE 'status' THEN Idx END) ,
				@created_atIdx = max(CASE WHEN item LIKE 'created_at' THEN Idx END) ,
				@updated_atIdx = max(CASE WHEN item LIKE 'updated_at' THEN Idx END) ,
				@payment_methodIdx = max(CASE WHEN item LIKE 'payment_method' THEN Idx END) ,
				@Payment_ReferenceIdx = max(CASE WHEN item LIKE 'Payment Reference' THEN Idx END) ,
				@Delivery_dateIdx = max(CASE WHEN item LIKE 'Delivery_date' THEN Idx END) ,
				@ProductReturn_PickUpDateIdx = max(CASE WHEN item LIKE 'ProductReturn_PickUpDate' THEN Idx END) ,
				@PaymentAmountIdx = max(CASE WHEN item LIKE 'PaymentAmount' THEN Idx END) ,
				@ProductReturnIDIdx = max(CASE WHEN item LIKE 'ProductReturnID' THEN Idx END) ,
				@ProductreturnamountallocatedIdx = max(CASE WHEN item LIKE 'Productreturnamountallocated' THEN Idx END) ,@SalesordertypeIdx = max(CASE WHEN item LIKE 'Salesordertype' THEN Idx END) ,
				@Payment_DueDateIdx = max(CASE WHEN item LIKE 'due_date' THEN Idx END) ,
				@Order_BookingIDIdx = max(CASE WHEN item LIKE 'wms_booking_id' THEN Idx END) ,
				@SORef = max(CASE WHEN item LIKE 'SalesOrderReferenceNumber' THEN Idx END) FROM ( SELECT ROW_NUMBER() OVER ( ORDER BY ( SELECT NULL ) ) AS Idx ,Item 
				FROM Users.dbo.SplitStrings_XML(@payloadHeader, ';') ) tbla

				INSERT INTO AYO2ISMSInboundRaw (batchid,lineid,payload,STATUS,ProcessDate,type,filename)
				SELECT @batchid AS batchid,newid() AS lineid,payload,'N' AS STATUS
					,@ProcessDate AS ProcessDate
					,CASE 
						WHEN (
								SELECT item
								FROM (
									SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS Idx,Item
									FROM Users.dbo.SplitStrings_XML(payload, ';')
									) tbla
								WHERE idx = @SalesordertypeIdx
								) = '"I"'
							THEN 'Invoice'
						WHEN (
								SELECT item
								FROM (
									SELECT ROW_NUMBER() OVER (
											ORDER BY (
													SELECT NULL
													)
											) AS Idx
										,Item
									FROM Users.dbo.SplitStrings_XML(payload, ';')
									) tbla
								WHERE idx = @SalesordertypeIdx
								) = '"P"'
							THEN 'CreditNote'
						ELSE 'Header'
						END AS type
					,@filename AS filename
				FROM #AYO2ISMSInboundRaw

				DROP TABLE #AYO2ISMSInboundRaw
			END --[Preconditioning]

			SET @result = 'success'

			INSERT INTO AYO2ISMSInboundLogs (
				batchid
				,filename
				,ModuleName
				,escalation
				,TEXT
				,DATETIME
				)
			VALUES (
				@batchid
				,@filename
				,'[SP_AYO2ISMS_BulkInsert]'
				,'I'
				,'Bulk Insert process completed'
				,getdate()
				)
		END

		COMMIT TRANSACTION
	END TRY

	BEGIN CATCH
		ROLLBACK TRANSACTION
		IF ERROR_NUMBER() = 1205
		BEGIN
			WAITFOR DELAY '00:00:00.05'
			GOTO RETRY
		END

		SET @result = 'Execution error on SP_AYO2ISMS_BulkInsert : ' + convert(NVARCHAR(15), ERROR_NUMBER()) + '-' + error_message()

		INSERT INTO AYO2ISMSInboundLogs (
			batchid
			,filename
			,ModuleName
			,escalation
			,TEXT
			,DATETIME
			)
		VALUES (
			@batchid
			,@filename
			,'[SP_AYO2ISMS_BulkInsert]'
			,'E'
			,@result
			,getdate()
			)

		SET @batchid = '00000000-0000-0000-0000-000000000000'

	END CATCH
END
