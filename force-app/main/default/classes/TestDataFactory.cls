@isTest
public with sharing class TestDataFactory {
    
    public static Id supplierContactRTId = [SELECT Id FROM RecordType WHERE Name = 'Supplier Contact' LIMIT 1].Id;
    public static final String ENV_VALUE = 'PROD';

    public static void insertENV(){
        insert new ENV__c(Env_value__c = ENV_VALUE); 
    }

    public static Account createAccount(String profile, String firstName, String lastName){
        String name = firstName + ' ' + lastName;
        Id consumerRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(profile).getRecordTypeId();
        return new Account(Name           = name.trim(),
                           RecordTypeId   = consumerRTId,
                           phone= '01123123',
                           billingcity='London',  
                           billingpostalcode='SW1635HJ',
                           billingcountry='United Kingdom',
                           billingstreet='address 1'
        );
    }
        public static Account createBusinessAccount(String profile, String firstName, String lastName, String accountId){
        String name = firstName + ' ' + lastName;
        Id consumerRTId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(profile).getRecordTypeId();
        return new Account(Name           = name.trim(),
                           RecordTypeId   = consumerRTId,
                           ID_BN__c = accountId,
                           phone= '01123123',                                                      
                           billingcity='London',
                           billingpostalcode='SW1635HJ',
                           billingcountry='United Kingdom',
                           billingstreet='address 1'
        );
    }

    public static Contact createContact(String accountID, String IDc){
        System.debug('In create contact');
        return new Contact( AccountId = accountID,
                            ID__c = IDc,
                            FirstName = 'test'+IDc,
                            LastName = 'testlast'+IDc,
                            Email = 'test'+IDc+'@test.com',
                            RecordTypeId = supplierContactRTId,
                            Birthdate = Date.newInstance(1992, 04, 12)
        );
    }

    public static Case createCase (String status, Date requestedMobilityDate){
        return new Case( Status = status, 
                         Requested_Mobility_Date__c = requestedMobilityDate);
    }

    public static Opportunity createOpportunity(string sName){
        return new Opportunity(Name = sName);
    }

    public static Supplier_in_Settlement__c createSupplierInSettlement(String sName,String accId,String settlementId,String hanamId){
        return new Supplier_in_Settlement__c(Hanam_ID__c = hanamId,
                                            Name=sName,
                                            Supplier__c =accId,
                                            Settlement__c =settlementId );
        
    }

    public static Settlement__c createSettlement(String sName){
        return new Settlement__c(Name = sName,
                                StartDate__c = Date.newInstance(2022, 02, 13),
                                EndDate__c = Date.newInstance(2023, 02, 13));
    }

    public static Contract__c createCustomContract(String contractNumber,String suppId ){
        return new Contract__c(Name = contractNumber,
                                Private__c = true,
                                Status__c = 'Active',
                                Supplier_License__c=suppId);
    }

    public static Meter__c createMeter(String customerContractId,String meterNumber){
        return new Meter__c(Customer_Contract__c = customerContractId,
                            Name = meterNumber,
                            ShortNumber__c = '12345678',
                            Voltage__c = 'Low',
                            MultiplyingFactor__c=2,
                            KVA__c = 100);
    }
        
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {    
            // Create a fake response
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"access_token":"8UT28QKGORMivFqne-6PMRLdTYk3AS0mcxdVwRJEwYsTjwZjqGopk1TRzGX7vHSZpFNFL3HOmX3RKZrQkBap3b16j-XVkwArdDbhusArOBGzYsD1cpA8B87N_RedJrd9btvq2i22cAjPvyJLSVMc297U0V9YZ9rJ3tM429G8mglnsUNUVJJi_nnTJAN6-H038B4Y1aQeRQZVdU72Nr942eYZ3fXv1HXfxwYUZgWyYO5juVaVnoq_ZJHcrFGXfNp5LVrNlnEibHhJ2RGeD-MYKhyVjfkTrATGQhYY--OVCOemUyWKTlwgwBFjgzfpQfOq79raEglOTgEF3Qx78RY2-nBNvgOTRMET4B2fT17Q8EN4UCQLxGZTGq1ACN5j2B3YKT7isjzwAgysloYGJsL4j4D8dCGKgWBO0rTXwx7MfkNsX5TjAYRNCip5vTSRXeSBqhjM_TtwbKCA0HexikSz-XryZT7pKGYhjfRCXtWudd7OUjFYoDRfKTiAhjNk5yJj","token_type":"bearer","expires_in":86400,".issued":"Thu, 25 Jun 2015 12:56:23 GMT",".expires":"Fri, 26 Jun 2015 12:56:23 GMT"}');
            res.setStatusCode(200);
            return res;
        }
    }
}