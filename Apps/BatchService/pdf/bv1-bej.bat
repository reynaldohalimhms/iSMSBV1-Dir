@echo off
REM UPLOAD DATA to AWS via CLI
set AppPath=E:\INTERFACE\SAMPOERNA\AWSCLIV2
set DestDir=\\hmsismsBEJprd.id.pmi\ftp_BEJ_prd$\3.PRD\Import\PDF\DN\ORDER\territory
set SourceFile=s3://src-export-misi/next_gen/bv1/outbound/vendor/pdf/dn_productreturn/a4/BEJ/

echo ----- START ----- >>E:\SSISFiles\iSMSBV1\Log\pdf\pdf_sync.LOG

 %AppPath%\aws.exe s3 sync %SourceFile% %DestDir% --profile MYHERO

echo    Error : %errorlevel%. >>E:\SSISFiles\iSMSBV1\pdf\pdf_sync.LOG
echo    Done  : %date% %time%. >>E:\SSISFiles\iSMSBV1\pdf\pdf_sync.LOG
echo ----- DONE ----- >>E:\SSISFiles\iSMSBV1\Log\pdf\pdf_sync.LOG