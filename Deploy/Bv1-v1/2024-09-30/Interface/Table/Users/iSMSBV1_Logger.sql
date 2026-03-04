-- USERS.dbo.iSMSBV1_Logger definition

-- Drop table

-- DROP TABLE USERS.dbo.iSMSBV1_Logger;

CREATE TABLE USERS.dbo.iSMSBV1_Logger (
	jobname varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	filename varchar(70) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	startjob_date datetime NULL,
	endjob_date datetime NULL,
	status nvarchar(12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	sequence_number bigint NULL,
	error_msg varchar(1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	activity_msg varchar(5000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);