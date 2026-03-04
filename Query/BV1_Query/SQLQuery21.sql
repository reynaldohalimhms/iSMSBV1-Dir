USE [ISMSINTDB_ID]
GO

/****** Object:  Table [dbo].[iSMSBV1_InvoiceCreditNoteRaw]    Script Date: 8/22/2024 2:38:53 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[iSMSBV1_InvoiceCreditNoteRaw](
    invoice_id uniqueidentifier null,
	[invoice_code] [varchar](20) NULL,
	[credit_note_code] [varchar](40) NULL,
	[allocated_amount] [decimal](19, 4) NULL,
	[ayo_invoice_code] [varchar](20) NULL,
	[ayo_credit_note_code] [varchar](20) NULL,
	[updated_at] [datetime] NULL,
	[csv_filename] [varchar](40) NULL,
	[file_sequence] [bigint] NULL,
	area_code varchar
) ON [PRIMARY]
GO


