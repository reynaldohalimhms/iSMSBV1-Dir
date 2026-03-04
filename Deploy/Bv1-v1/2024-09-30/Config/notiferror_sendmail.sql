declare @db nvarchar(100), @server nvarchar(100), @html nvarchar(50), @mailsbj nvarchar(100), @QueryParameter nvarchar(50),@VariableTextForAttachment nvarchar(100)


SET @db  = 'USERS'
SET @server = 'PMICHLAUDEV42\QAS'

SET @html  = 'iSMSBV1ErrorJobNotification.html'
SET @mailsbj = '$$EMAILSUBJECT$$';
SET @QueryParameter = ''
SET @VariableTextForAttachment = ''

EXEC Users.dbo.ISMS_QTE 
	@ServerName = @server, 
	@DBName = @db, 
	@HTMLFileName = @html, 
	@MailSubject = @mailsbj
	--, @QueryParameter = @QueryParameter, 
	--@VariableTextForAttachment = @VariableTextForAttachment