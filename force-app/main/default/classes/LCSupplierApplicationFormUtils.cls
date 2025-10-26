/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 05-20-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
// Test: LCSupplierApplicationFormTest
public without sharing class LCSupplierApplicationFormUtils {

    public class LCSupplierApplicationFormException extends Exception {}
    public class LCSupplierApplicationFormSettlementException extends Exception {}
    public class LCSupplierApplicationFormReqTypeException extends Exception {}
    public class LCSupplierApplicationFormTypeOfRequestException extends Exception {}


    public static Map<String, Schema.RecordTypeInfo> caseRTMap = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName();
    public static Map<String, Schema.RecordTypeInfo> acctRTMap = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();

    private static String userType = '';
    public static String YES_HEBREW = 'כן';

    private static Map<String, Map<String, String>> requestInfoMap = new Map<String, Map<String, String>>{
        'mobility' => new Map<String, String>{
            'label' => System.Label.Mobility,
            'documentUrl' => 'https://docs.google.com/spreadsheets/d/16-EbQ2kBE9jlBe7u3c_KCRcKEP8WXUm4l0jWsJec6RU/edit?usp=sharing',
            'picklistValue' => 'Mobility',
            'rtDevName' => 'Mobility',
            'firstDate' => 'First_date_for_Mobility_Submission__c',
            'lastDate' => 'Last_date_for_Mobility_Submission__c'},
        'information' => new Map<String, String>{
            'label' => System.Label.Information,
            'documentUrl' => 'https://docs.google.com/spreadsheets/d/16-EbQ2kBE9jlBe7u3c_KCRcKEP8WXUm4l0jWsJec6RU/edit?usp=sharing',
            'picklistValue' => 'Information',
            'rtDevName' => 'Information'},
        'endDeal' => new Map<String, String>{
            'label' => System.Label.End_Deal,
            'documentUrl' => 'https://docs.google.com/spreadsheets/d/16-EbQ2kBE9jlBe7u3c_KCRcKEP8WXUm4l0jWsJec6RU/edit?usp=sharing',
            'picklistValue' => 'End Deal',
            'rtDevName' => 'End_Deal',
            'firstDate' => 'First_Date_to_End_Deal_Submission__c',
            'lastDate' => 'Last_Date_to_End_Deal_Submission__c'},
        'IEC' => new Map<String, String>{
            'label' => System.Label.Request_Type_IEC,
            'documentUrl' => 'https://docs.google.com/spreadsheets/d/1pOXJoSYSEwK4j1BMYDFZ0ZmQZzkwdi1x89AD-R_o4uU/edit#gid=0'
        },
        'HistoricalDistributor' => new Map<String,String>{
            'label' => System.Label.Request_Type_HD,
            'documentUrl' => 'https://docs.google.com/spreadsheets/d/1pOXJoSYSEwK4j1BMYDFZ0ZmQZzkwdi1x89AD-R_o4uU/edit#gid=0'
        }
    };

    public static void validateTypeOfRequest(String typeOfRequest) {
    List<String> validTypeOfRequest = new List<String>{'IEC', 'HistoricalDistributor'};
          try {
        if (String.isBlank(typeOfRequest) || !validTypeOfRequest.contains(typeOfRequest)) {
            throw new LCSupplierApplicationFormTypeOfRequestException(system.Label.Invalid_Type_Of_Req);
        }
     } catch (LCSupplierApplicationFormTypeOfRequestException e) {
            System.debug('Invalid typeOfRequest error: ' + e.getMessage());
            throw e; 
        }
        
    }

    public static Id getRequestRTId(String requestType) {
        return caseRTMap.get(requestInfoMap.get(requestType).get('rtDevName')).getRecordTypeId();
    }

    public static String getRequestLabel(String requestType) {
        return requestInfoMap.get(requestType).get('label');
    }

    public static String getRequestDocumentUrl(String requestType) {
        return requestInfoMap.get(requestType).get('documentUrl');
    }

    public static String getRequestPicklistValue(String requestType) {
        
        List<String> requestTypeValues = new List<String>{'mobility', 'information', 'endDeal'};
        try {
        System.debug('Invalid request type: ' + requestType);
        if (String.isBlank(requestType) || !requestTypeValues.contains(requestType)) {
            System.debug('Invalid request type: ' + requestType);
            throw new LCSupplierApplicationFormReqTypeException(System.Label.Invalid_request_type);
        }
        } catch (LCSupplierApplicationFormReqTypeException e) {
            System.debug('Invalid request type error: ' + e.getMessage());
            throw e; 
        }
        return requestInfoMap.get(requestType).get('picklistValue');
}

    public static String getRequestFirstDate(String requestType) {
        return requestInfoMap.get(requestType).get('firstDate');
    }

    public static String getRequestLastDate(String requestType) {
        return requestInfoMap.get(requestType).get('lastDate');
    }

    public static User obtainUserDetails() {
        List<User> currentUserList = [SELECT Id, AuthorizedSignature__c, User_Type__c, Profile_Name__c, ContactId, Contact_Id__c, Account_Id__c, Contact.AuthorizedSignature__c, Contact.AccountId
                                      FROM User
                                      WHERE Id =: UserInfo.getUserId()
                                      AND (ContactId != null
                                      OR (Profile_Name__c = 'API Supplier' 
                                      AND AuthorizedSignature__c = true))
                                      LIMIT 1];

        if (currentUserList.isEmpty()) {
           throw new LCSupplierApplicationFormException(System.Label.Login_as_community_user);
        }else{
            userType = currentUserList[0].User_Type__c;
        }

        return currentUserList.get(0);
    }

    public static Supplier_Application__c obtainApplicationDetails(String applicationId) {
        Supplier_Application__c application;

        List<Supplier_Application__c> applicationList = [SELECT Id, Name, Deal_Start_Date__c, End_Deal_Date__c,Request_Date__c, Submission_Date__c, Supplier_in_Settlement__c, Submission_Date__r.First_date_for_Mobility_Submission__c, 
                                                         Submission_Date__r.Last_date_for_Mobility_Submission__c, Submission_Date__r.First_Date_to_End_Deal_Submission__c, Submission_Date__r.Last_Date_to_End_Deal_Submission__c, Supplier__c, Application_Contact_Reference__c
                                                         FROM Supplier_Application__c
                                                         WHERE Id =: applicationId
                                                         LIMIT 1];

        if (!applicationList.isEmpty()) {
            application = applicationList.get(0);
        }

        return application;
    }

    public static List<Submission_Date__c> obtainSubmissionDates() {
        List<Submission_Date__c> submissionDates = [SELECT Id, Last_Date_to_End_Deal_Submission__c, First_Date_to_End_Deal_Submission__c,
                                                    Last_date_for_Mobility_Submission__c, First_date_for_Mobility_Submission__c
                                                    FROM Submission_Date__c];
        return submissionDates;
    }

    public static Supplier_in_Settlement__c obtainSupplierInSettlement(String supplierId, String settlementId) {
        System.debug('$$$abrvalg' + obtainSupplierInSettlements(supplierId, settlementId));
        return obtainSupplierInSettlements(supplierId, settlementId).get(0);
    }

    public static List<Supplier_in_Settlement__c> obtainSupplierInSettlements(String supplierId) {
        return obtainSupplierInSettlements(supplierId, null);
    }

    /*private static List<Supplier_in_Settlement__c> obtainSupplierInSettlements(String supplierId, String settlementId) {
        System.debug('####supplId ====> ' + supplierId);
        String query = 'SELECT Id, Name, Status__c, Total_Limit_In_Use__c, Total_Old_Settlement_Limit__c, Settlement__c'
                          + ', Settlement__r.Name, Settlement__r.StartDate__c, Settlement__r.total_limit_is_max__c, Settlement__r.RecordType.Name'
                        + ' FROM Supplier_in_Settlement__c'
                        + ' WHERE Supplier__c =: supplierId';
        query += settlementId == null ? '' : ' AND Settlement__c =: settlementId';
        if (userType == 'External Users') {
            query += ' AND Settlement__r.ManufacturerSettlement__c = false';
        }
        System.debug('$$$$query ====> ' + query);
        return Database.query(query);
    }*/

    private static List<Supplier_in_Settlement__c> obtainSupplierInSettlements(String supplierId, String settlementId) {
        System.debug('####supplId ====> ' + supplierId);
        System.debug('####settlementId ====> ' + settlementId);
        String query = 'SELECT Id, Name, Status__c, Total_Limit_In_Use__c, Total_Old_Settlement_Limit__c, Settlement__c'
                    + ', Settlement__r.Name, Settlement__r.StartDate__c, Settlement__r.total_limit_is_max__c, Settlement__r.RecordType.Name'
                    + ' FROM Supplier_in_Settlement__c'
                    + ' WHERE Supplier__c = :supplierId';
        query += settlementId == null ? '' : ' AND Settlement__c = :settlementId';
        if (userType == 'External Users') {
            query += ' AND Settlement__r.ManufacturerSettlement__c = false';
        }
        System.debug('$$$$query ====> ' + query);
        List<Supplier_in_Settlement__c> results;
        results = Database.query(query);
        if (results.isEmpty()) {
            throw new LCSupplierApplicationFormSettlementException(System.Label.Invalid_settlement_Id);
        }
        return results;
    }
}