-- USERS.dbo.iSMSBV1_MovementTemp definition

-- Drop table

-- DROP TABLE USERS.dbo.iSMSBV1_MovementTemp;

CREATE TABLE USERS.dbo.iSMSBV1_MovementTemp (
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