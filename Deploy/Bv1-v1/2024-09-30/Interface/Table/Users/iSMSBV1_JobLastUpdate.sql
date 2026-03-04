-- USERS.dbo.iSMSBV1_JobLastUpdate definition

-- Drop table

-- DROP TABLE USERS.dbo.iSMSBV1_JobLastUpdate;

CREATE TABLE USERS.dbo.iSMSBV1_JobLastUpdate (
	jobname varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	jobname_parent varchar(50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	area varchar(3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	startjob_at datetime NULL,
	endjob_at datetime NULL,
	job_type varchar(10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	exec_success bit NULL,
	job_task varchar(40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);