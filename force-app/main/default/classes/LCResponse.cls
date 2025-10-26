/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 08-07-2024
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
// Title : Response
// Description : used for return value for most of methods
// 
// Parameters :
//      - status        - Type: String - 'success', 'error' or 'warning' - used for displaing result of action
//      - message       - Type: String - contains message about result of action
//      - responseObj   - Type: Object - returns object that is result of action
global class LCResponse {

    @AuraEnabled
    public Object responseObj {get;set;}
    @AuraEnabled
    public Boolean isSuccess {get;set;}
    @AuraEnabled
    public Integer successRecords {get;set;}
    @AuraEnabled
    public Integer failedRecords {get;set;}

    public LCResponse() {}

    public LCResponse(Boolean status, String message) {
        this.isSuccess = status;
        this.responseObj = message;
    }

        public LCResponse(Boolean isSuccess, Integer successRecords, Integer failedRecords, String responseObj) {
        this.isSuccess = isSuccess;
        this.successRecords = successRecords;
        this.failedRecords = failedRecords;
        this.responseObj = responseObj;
    }

    public LCResponse(Boolean status, Object responseObj) {
        this.isSuccess = status;
        this.responseObj = responseObj;
    }


    public LCResponse(Object responseObj) {
        this(true, responseObj);
    }

    public LCResponse(Exception e) {
        this(false, e instanceof System.DmlException ? e.getDmlMessage(0) : e.getMessage());
    }

    public class LCResponseAPI {
       public Boolean Success {get;set;}
       public String Message {get;set;}

       
    public LCResponseAPI(Boolean success, String message) {
        this.Success = success;
        this.Message = message;
    }   
    }


}