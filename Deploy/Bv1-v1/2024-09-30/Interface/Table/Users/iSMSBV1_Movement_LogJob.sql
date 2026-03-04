-- USERS.dbo.iSMSBV1_Movement_LogJob definition

-- Drop table

-- DROP TABLE USERS.dbo.iSMSBV1_Movement_LogJob;

CREATE TABLE USERS.dbo.iSMSBV1_Movement_LogJob (
	movement_code varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	interface_status bit NULL,
	created_at datetime NOT NULL,
	modified_at datetime NOT NULL
);