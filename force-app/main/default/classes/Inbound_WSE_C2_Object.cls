global inherited sharing class Inbound_WSE_C2_Object {

    global class Inbound_WSE_C2Request{
        global String recordID{get;set;}
        
        global Validations[] validation{get;set;}
        global String notes{get;set;}
        global Integer docStatus{get;set;}
        global Blob signedDocument{get;set;}
    }

    global class Validations{
        global Signatures[] signatures{get;set;}
    }
    global class Signatures{
        global String signerId{get;set;}
        global String signerHebName{get;set;}
        global String signerEmail{get;set;}
        global String signerName{get;set;}
        global String companyId{get;set;}
        global String companyHebName{get;set;}
        global String signatureDate{get;set;}
        global Integer sigResult{get;set;}
    }

    global class FullResponse{
        global String status{get;set;}
        global String errorMessage{get;set;}
    }
}