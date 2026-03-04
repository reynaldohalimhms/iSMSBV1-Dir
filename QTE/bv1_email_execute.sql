declare @db varchar(100), @server varchar(100), @html varchar(50), @mailsbj nvarchar(100), @QueryParameter varchar(50),@VariableTextForAttachment varchar(max)

SET @db  = 'USERS'
SET @server = 'PMICHLAUDEV42\QAS'

SET @html  = 'iSMSBV1EmailNotification.html'
SET @mailsbj = '$$EMAILSUBJECT$$'
SET @QueryParameter = ''
SET @VariableTextForAttachment = '$$ATTACHMENT$$'

IF ISNULL(@VariableTextForAttachment,'') <> '' 
BEGIN
	EXEC Users.dbo.ISMS_QTE @ServerName = @server, @DBName = @db, @HTMLFileName = @html, @MailSubject = @mailsbj,@VariableTextForAttachment = @VariableTextForAttachment
END
ELSE 
BEGIN
	EXEC Users.dbo.ISMS_QTE @ServerName = @server, @DBName = @db, @HTMLFileName = @html, @MailSubject = @mailsbj
END	
