-- USERS.dbo.iSMSBV1_LastRunJob definition

-- Drop table

-- DROP TABLE USERS.dbo.iSMSBV1_LastRunJob;

CREATE TABLE USERS.dbo.iSMSBV1_LastRunJob (
	jobname varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	servername varchar(20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	lastrun_at datetime NULL,
	running_number bigint NULL,
	job_type varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);