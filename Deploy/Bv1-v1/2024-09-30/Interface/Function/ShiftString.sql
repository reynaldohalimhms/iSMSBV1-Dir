USE [USERS]
GO

/****** Object:  UserDefinedFunction [dbo].[ShiftString]    Script Date: 9/24/2024 3:25:51 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[ShiftString](@input NVARCHAR(MAX))
RETURNS NVARCHAR(MAX)
AS
BEGIN
    DECLARE @output NVARCHAR(MAX) = '';
    DECLARE @i INT = 1;
    DECLARE @len INT = LEN(@input);
    DECLARE @char CHAR(1);

    WHILE @i <= @len
    BEGIN
        SET @char = SUBSTRING(@input, @i, 1);
        SET @output = @output + dbo.ShiftCharacter(@char);
        SET @i = @i + 1;
    END

    RETURN @output;
END
GO

