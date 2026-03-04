SELECT
top 10
	rtrim(Customer.CustomerCode) as customer_code,  
	REPLACE(rtrim(Customer.CustomerName),'"','') as customer_name,  
	REPLACE(rtrim(Customer.CustomerRegisteredName),'"','') as customer_registered_name, 
	rtrim(CustomerType.CustomerTypeCode) as customer_type_code, 
	rtrim(CustomerType.CustomerTypeDescription) as customer_type_description, 
	REPLACE(rtrim(isnull(LatestContact.contact_name,'')),'"','') as contact_name, 
	isnull(replace(rtrim(rtrim(CustomerAddress.AddressLine01) + ' ' + rtrim(CustomerAddress.AddressLine02) + ' ' +  rtrim(CustomerAddress.AddressLine03)),'"',''),'') as customer_address,
	rtrim('') as trade_category_code,
	CONVERT(INT,rtrim(Customer.CustomerIsCreditCustomer)) as customer_is_credit, 
	rtrim('') as geographical_x, 
	rtrim('') as geographical_y, 
	rtrim('') as customer_bank_account_name_1,  
	rtrim('') as customer_bank_account_number_1,  
	rtrim('') as customer_bank_account_name_2,  
	rtrim('') as customer_bank_account_number_2,  
	rtrim('') as customer_bank_account_name_3,  
	rtrim('') as customer_bank_account_number_3,  
	rtrim('') as customer_bank_account_name_4,  
	rtrim('') as customer_bank_account_number_4,  
	rtrim('') as customer_bank_account_name_5,  
	rtrim('') as customer_bank_account_number_5, 
	rtrim('') as customer_classification, 
	CONVERT(INT,rtrim(Customer.CustomerPreOrder)) as customer_is_preorder, 
	CONVERT(INT,rtrim(customer.CustomerIsPKP)) as customer_is_pkp, 
	rtrim(LatestContact.ContactIDNumber) as identification_number,
	rtrim(isnull(Customer.CustomerTaxNumber,'')) as customer_tax_number,
	replace(rtrim(CustomerAddress.AddressCity),'"','') as customer_address_city,
	rtrim('') as territory_code, 
	rtrim('') AS district_code, 
	rtrim('') AS sales_point_code,  
	rtrim('') AS area_code,  
	rtrim(PriceCategoryType.PriceCategoryTypeCode) as sales_price_category_type_code, 
	rtrim(PriceCategoryType_1.PriceCategoryTypeCode)  as purchase_price_category_type_code, 
	'N' [status],
	CONVERT(VARCHAR(19), Customer.CustomerModDate, 120) updated_at
FROM [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].Customer WITH (NOLOCK)
	OUTER APPLY(
		SELECT
			TOP 1
			ca.CustomerAddressId, ca.CustomerAddress_AddressId, Address.AddressCity, Address.AddressLine01, Address.AddressLine02, Address.AddressLine03, Address.AddressGeographicalX, Address.AddressGeographicalY 
		FROM [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].CustomerAddress ca WITH (NOLOCK) 
		INNER JOIN [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].Address WITH (NOLOCK) ON ca.CustomerAddress_AddressId  = Address.AddressId 
		where ca.CustomerAddress_CustomerId  = Customer.CustomerId 
		ORDER BY ca.CustomerAddressModDate  DESC
	) CustomerAddress
	
	INNER JOIN [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].CustomerType WITH (NOLOCK) ON Customer.Customer_CustomerTypeId = CustomerType.CustomerTypeId 
	INNER JOIN [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].TradeCategory WITH (NOLOCK) ON Customer.Customer_TradeCategoryId = TradeCategory.TradeCategoryId 
	INNER JOIN [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].PriceCategoryType WITH (NOLOCK) ON Customer.Customer_PriceCategoryTypeId = PriceCategoryType.PriceCategoryTypeId 
	INNER JOIN [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].PriceCategoryType AS PriceCategoryType_1 WITH (NOLOCK) ON Customer.CustomerPurchase_PriceCategoryTypeId = PriceCategoryType_1.PriceCategoryTypeId 
	LEFT OUTER JOIN [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].InternalClassificationLevel WITH (NOLOCK) ON Customer.Customer_InternalClassificationLevelId = InternalClassificationLevel.InternalClassificationLevelId
	OUTER APPLY(
	SELECT
		TOP 1
		c.Contact_CustomerId,
		c.ContactIDNumber,
		c.ContactFirstName + ' ' + c.ContactLastName AS contact_name
	FROM [HMSSQLISMS03PRD.ID.PMI].[SMSIndonesia_ID_PRD].[dbo].Contact c WITH (NOLOCK) where c.Contact_CustomerId = Customer.CustomerId ORDER BY c.ContactModDate DESC
) LatestContact
WHERE (Customer.CustomerStatus = 'A') 