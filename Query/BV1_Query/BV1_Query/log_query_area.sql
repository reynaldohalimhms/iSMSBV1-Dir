use USERS;
select  sequence_number,jobname,job_task,area,filename,startjob_date,endjob_date,DATEDIFF(SECOND,startjob_date,endjob_date) duration, total_data from [dbo].iSMSBV1_LoggerQueryArea  
where jobname='bv1-transaction' and filename not like 'transaction%' and job_task is not null  order by DATEDIFF(SECOND,startjob_date,endjob_date) desc
--AND total_data =0 order by  DATEDIFF(SECOND,startjob_date,endjob_date) desc
 

 select max(DATEDIFF(SECOND,startjob_date,endjob_date)) from iSMSBV1_LoggerQueryArea where jobname='bv1-transaction' and filename not like 'transaction%' and job_task is not null AND total_data =0

select * from  [dbo].[iSMSBV1_JobLastUpdate] where area='bdg'

select ROW_NUMBER() over(partition by sequence_number order by filename) number, filename,sequence_number  from (
select distinct  
filename,sequence_number from [dbo].iSMSBV1_LoggerQueryArea where job_task is not null 
) as t
order by sequence_number desc

 
delete from [dbo].iSMSBV1_LoggerQueryArea where job_task is not null 

--TRUNCATE TABLE iSMSBV1_LoggerQueryArea

--alter table [iSMSBV1_LoggerQueryArea] alter column job_task varchar(70) null;

--EXEC sp_rename 'dbo.iSMSBV1_LoggerQueryArea.job_trans', 'job_task', 'COLUMN';

select top 100 * from 

--truncate table  iSMSBV1_LoggerQueryArea

select top 100 * from [dbo].[iSMSBV1_LoggerActivity] order by activity_startdate desc

select * from [dbo].[iSMSBV1_LastRunJob] order by lastrun_at desc; 

select top 10 * from ISMSINTDB_ID.dbo.iSMSBV1_Receipt_iSMS c ;