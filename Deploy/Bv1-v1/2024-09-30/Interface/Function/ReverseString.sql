USE [USERS]
GO

/****** Object:  UserDefinedFunction [dbo].[ReverseString]    Script Date: 9/24/2024 3:25:19 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[ReverseString](@input NVARCHAR(MAX))
RETURNS NVARCHAR(MAX)
AS
BEGIN
    DECLARE @output NVARCHAR(MAX) = '';
    DECLARE @i INT = LEN(@input);

    WHILE @i > 0
    BEGIN
        SET @output = @output + SUBSTRING(@input, @i, 1);
        SET @i = @i - 1;
    END

    RETURN @output;
END
GO

