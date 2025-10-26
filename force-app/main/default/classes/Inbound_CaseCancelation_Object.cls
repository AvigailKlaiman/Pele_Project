global inherited sharing class Inbound_CaseCancelation_Object {
    
    global String[] caseNumbers{get;set;}

    global class FullResponse{
        global String status{get;set;}
        global String errorMessage{get;set;}
        global Integer succeededRecords{get;set;}
        global Integer failedRecords{get;set;}
        global FailedRecordsStatus failedRecordsStatus{get;set;}
        global FailedRecordsCustomerExchange failedRecordsCustomerExchange{get;set;}
        global FailedRecordsSupplier FailedRecordsSupplier{get;set;}
        global List<String> succeededCaseNumbers { get; set; }
        
        public FullResponse() {
            succeededRecords = 0;
            failedRecords = 0;
            succeededCaseNumbers = new List<String>();
            status = '0 records succeeded.';
            // Initialize nested buckets to avoid nulls
            failedRecordsStatus = new FailedRecordsStatus();
            failedRecordsCustomerExchange = new FailedRecordsCustomerExchange();
            FailedRecordsSupplier = new FailedRecordsSupplier();
        }
    }

    global class FailedRecordsStatus{
        global String failureReason = System.Label.caseCancelationRest_StatusError;
        global Integer failedRecordsAmount{get;set;}
        global Set<String> caseNumbers{get;set;}
        public FailedRecordsStatus(){
            failedRecordsAmount = 0;
            caseNumbers = new Set<String>();
        }
    }
    
    global class FailedRecordsCustomerExchange{
        global String failureReason = System.Label.caseCancelationRest_CustomerExchangeError;
        global Integer failedRecordsAmount{get;set;}
        global Set<String> caseNumbers{get;set;}
        public FailedRecordsCustomerExchange(){
            failedRecordsAmount = 0;
            caseNumbers = new Set<String>();
        }
    }
    
    global class FailedRecordsSupplier{
        global String failureReason = System.Label.caseCancelationRest_BadSupplierError;
        global Integer failedRecordsAmount{get;set;}
        global Set<String> caseNumbers{get;set;}
        public FailedRecordsSupplier(){
            failedRecordsAmount = 0;
            caseNumbers = new Set<String>();
        }
    }
}