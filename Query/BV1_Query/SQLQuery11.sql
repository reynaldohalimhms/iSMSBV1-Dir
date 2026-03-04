
select * from iSMSBV1_JobLastUpdate where jobname='bv1-transaction' and job_type='outbound' and job_task='' order by endjob_at desc;
select * from iSMSBV1_JobLastUpdate where jobname='bv1-transaction' and job_type='outbound' order by endjob_at desc;

EXEC sp_rename 'iSMSBV1_JobLastUpdate.previousrun_at', 'startjob_at', 'COLUMN';
EXEC sp_rename 'iSMSBV1_JobLastUpdate.lastrun_at', 'endjob_at', 'COLUMN';

delete from iSMSBV1_JobLastUpdate where jobname='bv1-transaction'

SELECT LEN('sales_order_movement_product')

alter table iSMSBV1_JobLastUpdate alter column job_task varchar(40) null

update iSMSBV1_JobLastUpdate set startjob_at= '2024-09-24 06:00:00' where jobname='bv1-transaction' and job_type='outbound' and job_task=''



