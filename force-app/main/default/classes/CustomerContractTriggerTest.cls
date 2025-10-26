@isTest
public with sharing class CustomerContractTriggerTest {

    @TestSetup
    static void setup(){
        Contract__c contr = new Contract__c(Status__c = 'Active', Private__c = true);
        insert contr;
    }

    @isTest
    public static void CreatePortalUserTest(){
        Contract__c contr = [SELECT Id, Status__c, Private__c FROM Contract__c LIMIT 1];
        contr.Status__c = 'Inactive';
        update contr;
    }
    
}