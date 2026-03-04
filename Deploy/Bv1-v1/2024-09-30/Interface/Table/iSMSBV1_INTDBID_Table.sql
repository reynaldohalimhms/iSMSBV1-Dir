-- ISMSINTDB_ID.dbo.iSMSBV1_BPPB_Number definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_BPPB_Number;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_BPPB_Number (
	journey_code varchar(16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	bppb_number varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	status_journey bit NULL,
	log_moddate datetime NULL
);
 CREATE  UNIQUE CLUSTERED INDEX iSMSBV1_BPPB_Number_journey_code_IDX ON dbo.iSMSBV1_BPPB_Number (  journey_code ASC  , bppb_number ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_journey_code_IDX ON dbo.iSMSBV1_BPPB_Number (  journey_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_BPPB_Number_Log definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_BPPB_Number_Log;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_BPPB_Number_Log (
	position_id varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	journey_id varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	mod_date datetime NULL,
	journey_status bit NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_CreditNoteInvoice_Log definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_CreditNoteInvoice_Log;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_CreditNoteInvoice_Log (
	CreditNoteId varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceId varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNoteInvoiceAmount decimal(38,0) NULL,
	action_type varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteRaw (
	invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	credit_note_code varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	allocated_amount decimal(19,4) NULL,
	ayo_invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoiceCreditNoteResult (
	area_code varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	credit_note_code varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	allocated_amount decimal(19,4) NULL,
	ayo_invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);
 CREATE NONCLUSTERED INDEX iSMSBV1_InvoiceCreditNoteResult_area_code_IDX ON dbo.iSMSBV1_InvoiceCreditNoteResult (  area_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE CLUSTERED INDEX iSMSBV1_InvoiceCreditNoteResult_ayo_invoice_code_IDX ON dbo.iSMSBV1_InvoiceCreditNoteResult (  ayo_invoice_code ASC  , ayo_credit_note_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_InvoiceCreditNoteResult_invoice_code_IDX ON dbo.iSMSBV1_InvoiceCreditNoteResult (  invoice_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentRaw (
	invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	allocated_amount decimal(19,4) NULL,
	ayo_invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_receipt_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_InvoicePaymentResult (
	invoice_payment_id uniqueidentifier NULL,
	invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	allocated_amount decimal(19,4) NULL,
	ayo_invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_receipt_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL,
	area_code varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_LogInboundTransaction definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_LogInboundTransaction;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_LogInboundTransaction (
	area varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	database_name varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	table_name varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	action_type varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	descsription varchar(4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	created_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_LogTransaction definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_LogTransaction;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_LogTransaction (
	file_name varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	tablename varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	msg varchar(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	exec_status bit NULL,
	exec_date datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_MovementEndPointResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementEndPointResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementEndPointResult (
	MovementEndPointId uniqueidentifier NULL,
	MovementEndPointStockStatus nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementEndPointType nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementEndPoint_BusnOperationSiteId uniqueidentifier NULL,
	MovementEndPoint_CustomerId uniqueidentifier NULL,
	MovementEndPoint_EmployeeId uniqueidentifier NULL,
	MovementEndPoint_LocationId uniqueidentifier NULL,
	MovementEndPoint_JobFunctionId uniqueidentifier NULL,
	MovementEndPoint_PositionId uniqueidentifier NULL,
	MovementEndPoint_MovementProductListId uniqueidentifier NULL,
	MovementEndPointModUserId uniqueidentifier NULL,
	MovementEndPointModDate datetime NULL,
	MovementEndPointDDMSiteId uniqueidentifier NULL,
	MovementEndPointDDMBatch int NULL,
	TransactionCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	TransactionType varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AreaCode varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementEndPointTarget varchar(4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);
 CREATE NONCLUSTERED INDEX iSMSBV1_MovementEndPointResult_AreaCode_IDX ON dbo.iSMSBV1_MovementEndPointResult (  AreaCode ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_MovementEndPointResult_MovementEndPointId_IDX ON dbo.iSMSBV1_MovementEndPointResult (  MovementEndPointId ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementProductListResult (
	movement_product_list_id uniqueidentifier NULL,
	movement_product_list_moduserid uniqueidentifier NULL,
	movement_product_list_moddate datetime NULL,
	movement_product_list_ddmsiteid uniqueidentifier NULL,
	movement_product_list_ddm_batch int NULL,
	transaction_ayo_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	transaction_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	transaction_type varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	transaction_product_code varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);
 CREATE CLUSTERED INDEX iSMSBV1_MovementProductListResult_movement_product_list_id_IDX ON dbo.iSMSBV1_MovementProductListResult (  movement_product_list_id ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_MovementResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementResult (
	MovementId uniqueidentifier NULL,
	MovementCode nchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementDescription varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementDate smalldatetime NULL,
	MovementReason varchar(255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementStatus nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	Movement_CancellationReasonId uniqueidentifier NULL,
	MovementLegalNumber varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	Movement_MovementTypeId uniqueidentifier NULL,
	MovementFrom_MovementEndPointId uniqueidentifier NULL,
	MovementTo_MovementEndPointId uniqueidentifier NULL,
	MovementRedirect_MovementEndPointId uniqueidentifier NULL,
	Movement_TransportCompanyId uniqueidentifier NULL,
	MovementTransportCompanyVehiclePlateNumber varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementTransportCompanyDriverName varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementTransportCompanyLicenceNumber varchar(16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementTransportCompanyContractNumber varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementFrom_JourneyId uniqueidentifier NULL,
	MovementTo_JourneyId uniqueidentifier NULL,
	Movement_SalesOrderId uniqueidentifier NULL,
	Movement_PurchaseOrderId uniqueidentifier NULL,
	Movement_ReconciliationId uniqueidentifier NULL,
	MovementParent_MovementId uniqueidentifier NULL,
	MovementPosted bit NULL,
	MovementPrinted bit NULL,
	MovementModUserId uniqueidentifier NULL,
	MovementModDate datetime NULL,
	MovementDDMSiteId uniqueidentifier NULL,
	MovementDDMBatch int NULL,
	MovementIsPostedToItrack bit NULL,
	MovementIsPostedAfterCancellation bit NULL,
	MovementReferenceId varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AreaCode varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);
 CREATE NONCLUSTERED INDEX iSMSBV1_MovementResult_AreaCode_IDX ON dbo.iSMSBV1_MovementResult (  AreaCode ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE CLUSTERED INDEX iSMSBV1_MovementResult_MovementCode_IDX ON dbo.iSMSBV1_MovementResult (  MovementCode ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_MovementResult_MovementId_IDX ON dbo.iSMSBV1_MovementResult (  MovementId ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_MovementTemp definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementTemp;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_MovementTemp (
	movement_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	plant_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_type_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	courier varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_date datetime NULL,
	movement_status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_Movement_LogJob definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_Movement_LogJob;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_Movement_LogJob (
	movement_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	interface_status bit NULL,
	created_at datetime NOT NULL,
	modified_at datetime NOT NULL
);
 CREATE NONCLUSTERED INDEX iSMSBV1_Movement_LogJob_modified_at_IDX ON dbo.iSMSBV1_Movement_LogJob (  modified_at ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE CLUSTERED INDEX iSMSBV1_Movement_LogJob_movement_code_IDX ON dbo.iSMSBV1_Movement_LogJob (  movement_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_Movement_iSMS definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_Movement_iSMS;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_Movement_iSMS (
	MovementId uniqueidentifier NULL,
	MovementCode nchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementDescription varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementDate smalldatetime NULL,
	MovementReason varchar(255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementStatus nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	Movement_CancellationReasonId uniqueidentifier NULL,
	MovementLegalNumber varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	Movement_MovementTypeId uniqueidentifier NULL,
	MovementFrom_MovementEndPointId uniqueidentifier NULL,
	MovementTo_MovementEndPointId uniqueidentifier NULL,
	MovementRedirect_MovementEndPointId uniqueidentifier NULL,
	Movement_TransportCompanyId uniqueidentifier NULL,
	MovementTransportCompanyVehiclePlateNumber varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementTransportCompanyDriverName varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementTransportCompanyLicenceNumber varchar(16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementTransportCompanyContractNumber varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	MovementFrom_JourneyId uniqueidentifier NULL,
	MovementTo_JourneyId uniqueidentifier NULL,
	Movement_SalesOrderId uniqueidentifier NULL,
	Movement_PurchaseOrderId uniqueidentifier NULL,
	Movement_ReconciliationId uniqueidentifier NULL,
	MovementParent_MovementId uniqueidentifier NULL,
	MovementPosted bit NULL,
	MovementPrinted bit NULL,
	MovementModUserId uniqueidentifier NULL,
	MovementModDate datetime NULL,
	MovementDDMSiteId uniqueidentifier NULL,
	MovementDDMBatch int NULL,
	MovementIsPostedToItrack bit NULL,
	MovementIsPostedAfterCancellation bit NULL,
	MovementReferenceId varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AreaCode varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PaymentRaw (
	receipt_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_date datetime NULL,
	receipt_type varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	is_payment_collection bit NULL,
	payment_form_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_legal_number varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_name varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	confirmation_no_block_customer varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_point_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_due_date datetime NULL,
	receipt_reference_number varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_amount decimal(19,2) NULL,
	status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_receipt_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PaymentResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PaymentResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PaymentResult (
	receipt_id uniqueidentifier NULL,
	receipt_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_date datetime NULL,
	receipt_type varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	is_payment_collection bit NULL,
	payment_form_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_legal_number varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_name varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	confirmation_no_block_customer varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_point_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_due_date datetime NULL,
	receipt_reference_number varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	receipt_amount decimal(19,2) NULL,
	status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_receipt_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);
 CREATE CLUSTERED INDEX iSMSBV1_PaymentResult_ayo_receipt_code_IDX ON dbo.iSMSBV1_PaymentResult (  ayo_receipt_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_PaymentResult_receipt_code_IDX ON dbo.iSMSBV1_PaymentResult (  receipt_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_PriceListRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PriceListRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PriceListRaw (
	start_active_date datetime NULL,
	price_category_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	product_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	price decimal(19,4) NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteProductRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteProductRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteProductRaw (
	purchase_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	product_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	price decimal(19,4) NULL,
	quantity int NULL,
	ayo_po_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteRaw (
	credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	credit_note_legal_number varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	credit_note_issue_date datetime NULL,
	credit_note_net_amount decimal(19,5) NULL,
	credit_note_status varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_po_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNoteResult (
	credit_note_id uniqueidentifier NULL,
	credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	credit_note_legal_number varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	credit_note_issue_date datetime NULL,
	credit_note_status varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_po_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_credit_note_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL,
	area_code varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);
 CREATE NONCLUSTERED INDEX iSMSBV1_PurchaseOrderCreditNoteResult_area_code_IDX ON dbo.iSMSBV1_PurchaseOrderCreditNoteResult (  area_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE CLUSTERED INDEX iSMSBV1_PurchaseOrderCreditNoteResult_ayo_po_code_IDX ON dbo.iSMSBV1_PurchaseOrderCreditNoteResult (  ayo_po_code ASC  , ayo_credit_note_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_PurchaseOrderCreditNoteResult_credit_note_code_IDX ON dbo.iSMSBV1_PurchaseOrderCreditNoteResult (  credit_note_code ASC  , purchase_order_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderCreditNote_iSMS (
	CreditNoteId uniqueidentifier NULL,
	CreditNoteCode varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNoteIssueDate smalldatetime NULL,
	CreditNoteLegalNumber varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNote_PurchaseOrderId uniqueidentifier NULL,
	CreditNote_BusnOperationSiteId uniqueidentifier NULL,
	CreditNoteDocumentCurrency_CurrencyId uniqueidentifier NULL,
	CreditNoteNetAmountDocCur decimal(17,4) NULL,
	CreditNoteOutStandingAmountDocCur decimal(17,4) NULL,
	CreditNoteBaseCurrency_CurrencyId uniqueidentifier NULL,
	CreditNoteNetAmountBasCur decimal(24,4) NULL,
	CreditNoteOriginal_CurrencyId uniqueidentifier NULL,
	CreditNoteSecondaryBase_CurrencyId uniqueidentifier NULL,
	CreditNoteNetAmountSbsCur decimal(17,4) NULL,
	CreditNote_PurchaseTypeId uniqueidentifier NULL,
	CreditNoteBilling_CustomerId uniqueidentifier NULL,
	CreditNotePaying_CustomerId uniqueidentifier NULL,
	CreditNote_PriceListId uniqueidentifier NULL,
	CreditNotePosted bit NULL,
	CreditNotePrinted bit NULL,
	CreditNote_CancellationReasonId uniqueidentifier NULL,
	CreditNotePurchaseOrderCopy bit NULL,
	CreditNoteAutoNumber bit NULL,
	CreditNoteSkipLegalNumber bit NULL,
	CreditNotePrefixCounter varchar(4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNotePositionSpecificCounter bit NULL,
	CreditNoteDueDate smalldatetime NULL,
	CreditNoteStatus nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNoteModUserId uniqueidentifier NULL,
	CreditNoteModDate datetime NULL,
	CreditNoteDDMSiteId uniqueidentifier NULL,
	CreditNoteDDMBatch int NULL,
	CreditNoteCustomerInvoiceNumber varchar(64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNoteCustomerInvoiceTaxNumber varchar(64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNoteCustomeraReturnNumber varchar(64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	CreditNoteCustomerIsPKP bit NULL,
	CreditNoteCustomerIsBuyBack bit NULL,
	CreditNoteCustomeraReturnTaxNumber varchar(64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AyoCreditNoteCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AyoCreditNoteLog varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AreaCode varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementProductRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementProductRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementProductRaw (
	purchase_order_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_qty_status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_qty int NULL,
	product_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_so_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderMovementRaw (
	movement_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_date datetime NULL,
	purchase_order_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	plant_code varchar(8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_type_code varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	courier varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_po_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderProductRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderProductRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderProductRaw (
	purchase_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	product_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	price decimal(19,4) NULL,
	quantity int NULL,
	ayo_po_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderRaw (
	purchase_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_name varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	bppb_number varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_type varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_point_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_order_date datetime NULL,
	pickup_date datetime NULL,
	price_list_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_order_net_amount decimal(19,5) NULL,
	status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	approval_status varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_po_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrderResult (
	purchase_order_id uniqueidentifier NULL,
	purchase_order_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_name varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	bppb_number varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_type varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_point_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	purchase_order_date datetime NULL,
	pickup_date datetime NULL,
	price_list_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	approval_status varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_po_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);
 CREATE CLUSTERED INDEX iSMSBV1_PurchaseOrderResult_ayo_po_code_IDX ON dbo.iSMSBV1_PurchaseOrderResult (  ayo_po_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_PurchaseOrderResult_purchase_order_code_IDX ON dbo.iSMSBV1_PurchaseOrderResult (  purchase_order_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_PurchaseOrderResult_purchase_order_id_IDX ON dbo.iSMSBV1_PurchaseOrderResult (  purchase_order_id ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_PurchaseOrder_iSMS (
	PurchaseOrderId uniqueidentifier DEFAULT newid() NULL,
	PurchaseOrderCode varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderOrderDate smalldatetime NULL,
	PurchaseOrderReferenceNumber varchar(16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderDeliveryType nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderDeliveryDate smalldatetime NULL,
	PurchaseOrder_PurchaseTypeId uniqueidentifier NULL,
	PurchaseOrderOrder_CustomerId uniqueidentifier NULL,
	PurchaseOrderDelivery_CustomerId uniqueidentifier NULL,
	PurchaseOredrBilling_CustomerId uniqueidentifier NULL,
	PurchaseOrderPaying_CustomerId uniqueidentifier NULL,
	PurchaseOrder_BusinessOperationSiteId uniqueidentifier NULL,
	PurchaseOrder_MovementTypeId uniqueidentifier NULL,
	PurchaseOrder_CancellationReasonId uniqueidentifier NULL,
	PurchaseOrder_ReasonId uniqueidentifier NULL,
	PurchaseOrderDiscountFor nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderPriceListFor nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderDocumentCurrencyForm nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderLicenseForm nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderBlockCustomerFrom nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderCreditLimitFrom nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderAllPriceCategory bit DEFAULT 0 NULL,
	PurchaseOrderOriginal_CurrencyId uniqueidentifier NULL,
	PurchaseOrderDocument_CurrencyId uniqueidentifier NULL,
	PurchaseOrderBase_CurrencyId uniqueidentifier NULL,
	PurchaseOrderSndBase_CurrencyId uniqueidentifier NULL,
	PurchaseOrder_PriceListId uniqueidentifier NULL,
	PurchaseOrderNetAmountDocCur decimal(17,4) NULL,
	PurchaseOrderNetAmountBasCur decimal(17,4) NULL,
	PurchaseOrderNetAmountSbsCur decimal(17,4) NULL,
	PurchaseOrder_ContactId uniqueidentifier NULL,
	PurchaseOrder_VisitId uniqueidentifier NULL,
	PurchaseOrderStatus nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	PurchaseOrderModUserId uniqueidentifier NULL,
	PurchaseOrderModDate datetime NULL,
	PurchaseOrderDDMSiteId uniqueidentifier NULL,
	PurchaseOrderDDMBatch int NULL,
	PurchaseOrderDSDRevision bit DEFAULT 0 NULL,
	AyoPOCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_ReceiptInvoice_iSMS definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_ReceiptInvoice_iSMS;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_ReceiptInvoice_iSMS (
	ReceiptInvoiceId uniqueidentifier NULL,
	ReceiptInvoice_ReceiptId uniqueidentifier NULL,
	ReceiptInvoice_InvoiceId uniqueidentifier NULL,
	ReceiptInvoiceInvoiceAmountDocCur decimal(17,4) NULL,
	ReceiptInvoiceAllocationAmountBasCur decimal(17,4) NULL,
	ReceiptInvoiceAllocationAmountSbsCur decimal(17,4) NULL,
	ReceiptInvoicePosted bit NULL,
	ReceiptInvoiceModUserId uniqueidentifier NULL,
	ReceiptInvoiceModDate datetime NULL,
	ReceiptInvoiceDDMSiteId uniqueidentifier NULL,
	ReceiptInvoiceDDMBatch int NULL,
	AyoInvoiceCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AyoReceiptCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AreaCode varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_Receipt_iSMS definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_Receipt_iSMS;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_Receipt_iSMS (
	ReceiptId uniqueidentifier NULL,
	ReceiptCode varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptDescription varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptDate smalldatetime NULL,
	ReceiptState nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptAmountDocCur decimal(17,4) NULL,
	ReceiptDocument_CurrencyId uniqueidentifier NULL,
	ReceiptAmountBasCur decimal(17,4) NULL,
	ReceiptBase_CurrencyId uniqueidentifier NULL,
	ReceiptAmountSbsCur decimal(17,4) NULL,
	ReceiptSndBase_CurrencyId uniqueidentifier NULL,
	ReceiptOutstandingAmountDocCur decimal(17,4) NULL,
	Receipt_ReceiptTypeId uniqueidentifier NULL,
	Receipt_BusnOperationSiteId uniqueidentifier NULL,
	Receipt_CustomerId uniqueidentifier NULL,
	Receipt_PaymentFormId uniqueidentifier NULL,
	Receipt_CancellationReasonId uniqueidentifier NULL,
	Receipt_BankId uniqueidentifier NULL,
	Receipt_BankBranchId uniqueidentifier NULL,
	ReceiptDueDate smalldatetime NULL,
	ReceiptBankAccount varchar(24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptReferenceNumber varchar(24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptLegalNumber varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptPosted bit NULL,
	ReceiptPrinted bit NULL,
	Receipt_ReconciliationItemId uniqueidentifier NULL,
	ReceiptModUserId uniqueidentifier NULL,
	ReceiptModDate datetime NULL,
	ReceiptDDMSiteId uniqueidentifier NULL,
	ReceiptDDMBatch int NULL,
	ReceiptConfirmationNumber varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	Receipt_VisitId uniqueidentifier NULL,
	ReceiptCashLimitApprovalCode varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ReceiptCashLimitDifference decimal(30,4) NULL,
	ReceiptCollection bit NULL,
	AyoReceiptCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceProductRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceProductRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceProductRaw (
	invoice_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	product_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	quantity int NULL,
	net_amount decimal(19,4) NULL,
	ayo_so_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceRaw (
	invoice_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_type varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	invoice_legal_number varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	invoice_issue_date datetime NULL,
	invoice_due_date datetime NULL,
	price_list_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	invoice_net_amount decimal(19,4) NULL,
	status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_so_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoiceResult (
	invoice_id uniqueidentifier NULL,
	invoice_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_type varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	invoice_legal_number varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	invoice_issue_date datetime NULL,
	invoice_due_date datetime NULL,
	price_list_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	invoice_net_amount decimal(19,4) NULL,
	status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_so_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_invoice_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL,
	area_code varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);
 CREATE CLUSTERED INDEX iSMSBV1_SalesOrderInvoiceResult_ayo_invoice_code_IDX ON dbo.iSMSBV1_SalesOrderInvoiceResult (  ayo_invoice_code ASC  , ayo_so_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoice_iSMS definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoice_iSMS;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderInvoice_iSMS (
	AreaCode varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AyoSOCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AyoInvoiceCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	AyoInvoiceCodeTrans varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderCode varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceId uniqueidentifier NOT NULL,
	InvoiceCode nvarchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	InvoiceIssueDate smalldatetime NOT NULL,
	InvoiceLegalNumber nvarchar(64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	Invoice_SalesOrderId uniqueidentifier NULL,
	Invoice_BusnOperationSiteId uniqueidentifier NULL,
	InvoiceDocumentCurrency_CurrencyId uniqueidentifier NULL,
	InvoiceNetAmountDocCur decimal(17,4) NOT NULL,
	InvoiceOutStandingAmountDocCur decimal(17,4) NOT NULL,
	InvoiceBaseCurrency_CurrencyId uniqueidentifier NULL,
	InvoiceNetAmountBasCur decimal(17,4) NOT NULL,
	InvoiceOriginal_CurrencyId uniqueidentifier NULL,
	InvoiceSecondaryBase_CurrencyId uniqueidentifier NULL,
	InvoiceNetAmountSbsCur decimal(17,4) NOT NULL,
	Invoice_SalesTypeId uniqueidentifier NULL,
	InvoiceBilling_CustomerId uniqueidentifier NULL,
	InvoicePaying_CustomerId uniqueidentifier NULL,
	Invoice_PriceListId uniqueidentifier NULL,
	InvoicePosted bit NOT NULL,
	InvoicePrinted bit NOT NULL,
	Invoice_CancellationReasonId uniqueidentifier NULL,
	InvoiceSalesOrderCopy bit NOT NULL,
	InvoiceDueDate smalldatetime NULL,
	InvoiceAutoNumber bit NOT NULL,
	InvoiceSkipLegalNumber bit NOT NULL,
	InvoicePrefixCounter nvarchar(4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoicePositionSpecificCounter bit NOT NULL,
	InvoiceIsGroupInvoice bit NOT NULL,
	InvoiceStatus nchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceModUserId uniqueidentifier NOT NULL,
	InvoiceModDate datetime NOT NULL,
	InvoiceDDMSiteId uniqueidentifier NOT NULL,
	InvoiceDDMBatch int NOT NULL,
	InvoiceNumberOfPrints smallint NULL,
	InvoiceCustomerNameInTaxID nvarchar(140) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceCustomerAddressInTaxID nvarchar(140) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceCustomerEmailAddress nvarchar(120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceCustomerIsPKP bit NOT NULL,
	InvoiceTaxNumber varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	InvoiceCustomerTaxNumber varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementProductRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementProductRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementProductRaw (
	sales_order_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	product_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	quantity int NULL,
	ayo_so_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderMovementRaw (
	movement_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	plant_code varchar(8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_type_code varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	bppb_number varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	movement_date datetime NULL,
	movement_status varchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_so_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderProductRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderProductRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderProductRaw (
	sales_order_code nvarchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	product_code nvarchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	quantity bigint NULL,
	net_amount decimal(19,4) NULL,
	ayo_so_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	updated_at datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderRaw (
	sales_order_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_name varchar(101) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	bppb_number varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_type varchar(24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(18) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_point_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_date datetime NULL,
	delivery_date datetime NULL,
	price_list_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_net_amount decimal(19,4) NULL,
	sales_order_status varchar(2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	confirmation_no_block_customer varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_ipad_order_id varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_booking_id varchar(36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	approval_status varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_so_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrderResult (
	sales_order_id uniqueidentifier NULL,
	sales_order_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_code varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	salesman_name varchar(101) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	bppb_number varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_type varchar(24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	customer_code varchar(18) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_point_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_date datetime NULL,
	delivery_date datetime NULL,
	price_list_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_net_amount decimal(19,4) NULL,
	sales_order_status varchar(2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	cancellation_reason varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	confirmation_no_block_customer varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_ipad_order_id varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sales_order_booking_id varchar(36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	approval_status varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	ayo_so_code varchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	updated_at datetime NULL,
	csv_filename varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	file_sequence bigint NULL,
	dbname varchar(30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	exec_success bit NULL,
	isms_created_at datetime NULL
);
 CREATE CLUSTERED INDEX iSMSBV1_SalesOrderResult_ayo_so_code_IDX ON dbo.iSMSBV1_SalesOrderResult (  ayo_so_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_SalesOrderResult_sales_order_code_IDX ON dbo.iSMSBV1_SalesOrderResult (  sales_order_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;
 CREATE NONCLUSTERED INDEX iSMSBV1_SalesOrderResult_sales_order_id_IDX ON dbo.iSMSBV1_SalesOrderResult (  sales_order_id ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_LogTransaction definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_LogTransaction;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_LogTransaction (
	file_name varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	tablename varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	msg varchar(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	exec_status bit NULL,
	exec_date datetime NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_SalesOrder_iSMS (
	SalesOrderId uniqueidentifier NOT NULL,
	SalesOrderCode nvarchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	SalesOrder_BusnOperationSiteId uniqueidentifier NULL,
	SalesOrder_CustomerId uniqueidentifier NOT NULL,
	SalesOrderDelivery_CustomerId uniqueidentifier NULL,
	SalesOrderBilling_CustomerId uniqueidentifier NULL,
	SalesOrderPaying_CustomerId uniqueidentifier NULL,
	SalesOrder_SalesTypeId uniqueidentifier NULL,
	SalesOrder_MovementTypeId uniqueidentifier NULL,
	SalesOrder_ContactId uniqueidentifier NULL,
	SalesOrderOrderDate smalldatetime NOT NULL,
	SalesOrderDeliveryDate smalldatetime NOT NULL,
	SalesOrderDeliveryType nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderMinimumConfirmationPercentage decimal(4,0) NULL,
	SalesOrderMinimumDeliveryPercentage decimal(4,0) NULL,
	SalesOrderMinimumCreditPercentage decimal(4,0) NULL,
	SalesOrderIsMultipleShipment bit NOT NULL,
	SalesOrderDiscountFor nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderPriceListFor nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderCreditLimitFrom nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderDocumentCurrencyFrom nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderReferenceNumber nvarchar(16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderPaymentTermFrom nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderLicenseDateFrom nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderBlockCustomerFrom nchar(1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrder_CancellationReasonId uniqueidentifier NULL,
	SalesOrder_ReasonId uniqueidentifier NULL,
	SalesOrderOriginal_CurrencyId uniqueidentifier NULL,
	SalesOrderDocument_CurrencyId uniqueidentifier NULL,
	SalesOrderBase_CurrencyId uniqueidentifier NULL,
	SalesOrderSndBase_CurrencyId uniqueidentifier NULL,
	SalesOrder_PriceListId uniqueidentifier NULL,
	SalesOrder_PaymentTermId uniqueidentifier NULL,
	SalesOrderNetAmountDocCur decimal(17,4) NULL,
	SalesOrderNetAmountBasCur decimal(17,4) NULL,
	SalesOrderNetAmountSbsCur decimal(17,4) NULL,
	SalesOrder_VisitId uniqueidentifier NULL,
	SalesOrder_GroupInvoiceId uniqueidentifier NULL,
	SalesOrderStatus nvarchar(2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderModUserId uniqueidentifier NOT NULL,
	SalesOrderModDate datetime NOT NULL,
	SalesOrderDDMSiteId uniqueidentifier NOT NULL,
	SalesOrderDDMBatch int NOT NULL,
	SalesOrderIsPostedToITrack bit NOT NULL,
	SalesOrderIsPostedAfterCancellation bit NOT NULL,
	SalesOrderConfirmationNumber nvarchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderIsRequestForCancellation bit NOT NULL,
	SalesOrderConfirmationNumberBlockedCustomer nvarchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrderIsBackOfficePreOrderSales bit NOT NULL,
	SalesOrderDSDRevision bit NOT NULL,
	SalesOrder_OriginalSalesOrderID uniqueidentifier NULL,
	SalesOrder_IpadOrderID nvarchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	SalesOrder_BookingID nvarchar(36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	Ayo_SalesOrderCode nvarchar(16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);


-- ISMSINTDB_ID.dbo.iSMSBV1_ServerConfig definition

-- Drop table

-- DROP TABLE ISMSINTDB_ID.dbo.iSMSBV1_ServerConfig;

CREATE TABLE ISMSINTDB_ID.dbo.iSMSBV1_ServerConfig (
	server_type varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	db_link varchar(32) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	db_name varchar(100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	area_code varchar(6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);
 CREATE NONCLUSTERED INDEX iSMSBV1_ServerConfig_area_code_IDX ON dbo.iSMSBV1_ServerConfig (  area_code ASC  )  
	 WITH (  PAD_INDEX = OFF ,FILLFACTOR = 100  ,SORT_IN_TEMPDB = OFF , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  )
	 ON [PRIMARY ] ;