-- USERS.dbo.iSMSBV1_LoggerActivity definition

-- Drop table

-- DROP TABLE USERS.dbo.iSMSBV1_LoggerActivity;

CREATE TABLE USERS.dbo.iSMSBV1_LoggerActivity (
	filename varchar(70) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	activityname varchar(70) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	activity_startdate datetime NULL,
	activity_endjobdate datetime NULL,
	activity_note varchar(MAX) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
);