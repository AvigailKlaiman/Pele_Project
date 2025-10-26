/*Request body exemple:
{
"caseNumbers": ["42142434", "41244654"]
}
*/
@RestResource(urlMapping = '/CaseCancelation/*')
global inherited sharing class Inbound_CaseCancelation_Rest {

    private static String message;

    @HttpPatch
    global static void cancelCases() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        Inbound_CaseCancelation_Object.FullResponse resp = new Inbound_CaseCancelation_Object.FullResponse();
        try {
            List<String> caseNumbersSet = validateAndDeserializeRequest(req);
            if (caseNumbersSet == null || caseNumbersSet.isEmpty()) {
                resp.status = 'Error';
                resp.errorMessage = 'caseNumbers is empty or missing';
                writeResponse(res, resp, 400);
                return;
            }
            resp = validateCases(caseNumbersSet);
            Utils_Global_Functions.insertLogWebService('Inbound', 'Info', 'Success', 'Inbound_CaseCancelation_Rest', '/services/apexrest/CaseCancelation/', 'CaseCancelation');
            Integer statusCode = (resp.errorMessage != null || resp.status == 'Error') ? 400 : 200;
            writeResponse(res, resp, statusCode);
        } catch (Exception ex) {
            resp.status = 'Error';
            resp.errorMessage = ex.getMessage();
            Utils_Global_Functions.insertLogWebService('Inbound', 'Error', ex.getMessage(), 'Inbound_CaseCancelation_Rest', '/services/apexrest/CaseCancelation/', 'CaseCancelation');
            writeResponse(res, resp, 500);
        }
    }

    // Helper to write response body
    private static void writeResponse(RestResponse res, Object resp, Integer statusCode) {
        res.statusCode = statusCode;
        if (resp instanceof Inbound_CaseCancelation_Object.FullResponse) {
            Inbound_CaseCancelation_Object.FullResponse fr = (Inbound_CaseCancelation_Object.FullResponse) resp;
            String jsonSTR = '{\n';
            jsonSTR += '    "success": {\n';
            jsonSTR += '        "status": ' + JSON.serialize(fr.status) + ',\n';
            jsonSTR += '        "succeededCaseNumbers": ' + JSON.serialize(fr.succeededCaseNumbers) + ',\n';
            jsonSTR += '        "succeededRecords": ' + JSON.serialize(fr.succeededRecords) + '\n';
            jsonSTR += '    },\n';
            jsonSTR += '    "failedRecordsStatus": ' + JSON.serialize(fr.failedRecordsStatus) + ',\n';
            jsonSTR += '    "failedRecordsCustomerExchange": ' + JSON.serialize(fr.failedRecordsCustomerExchange) + ',\n';
            jsonSTR += '    "FailedRecordsSupplier": ' + JSON.serialize(fr.FailedRecordsSupplier);
            if (fr.failedRecords != null && fr.failedRecords > 0) {
                jsonSTR += ',\n    "failedRecords": ' + JSON.serialize(fr.failedRecords);
            }
            if (fr.errorMessage != null) {
                jsonSTR += ',\n    "errorMessage": ' + JSON.serialize(fr.errorMessage);
            }
            jsonSTR += '\n}';
            res.responseBody = Blob.valueOf(jsonSTR);
        } else {
            res.responseBody = Blob.valueOf(prettyPrintJSON(JSON.serialize(resp)));
        }
    }

    public static String prettyPrintJSON(String json) {
    Integer indent = 0;
    Boolean inQuotes = false;
    String result = '';
        for (Integer i = 0; i < json.length(); i++) {
            String c = json.substring(i, i+1);
            if (c == '"') {
                inQuotes = !inQuotes;
            }
            if (!inQuotes && (c == '{' || c == '[')) {
                result += c + '\n' + String.valueOf('    ').repeat(++indent);
            } else if (!inQuotes && (c == '}' || c == ']')) {
                result += '\n' + String.valueOf('    ').repeat(--indent) + c;
            } else if (!inQuotes && c == ',') {
                result += c + '\n' + String.valueOf('    ').repeat(indent);
            } else {
                result += c;
            }
        }
        return result;
    }
    private static List<String> validateAndDeserializeRequest(RestRequest req){
        String reqBodyStr = req.requestBody != null ? req.requestBody.toString() : null;
        if (String.isBlank(reqBodyStr)) return null;
        Map<String, List<String>> caseNumbersSet = (Map<String, List<String>>) JSON.deserialize(reqBodyStr, Map<String, List<String>>.class);
        return caseNumbersSet != null ? caseNumbersSet.get('caseNumbers') : null;
    }
    private static Inbound_CaseCancelation_Object.FullResponse validateCases(List<String> caseIdsSet){
        System.debug('##caseNumbersSet==> ' + caseIdsSet);
        Id currentSupplierId = LCSupplierApplicationFormUtils.obtainUserDetails().Account_Id__c;
        System.debug('##currentSupplierId==> ' + currentSupplierId);

        Inbound_CaseCancelation_Object.FullResponse resp = new Inbound_CaseCancelation_Object.FullResponse(); // defaults set in constructor

        Inbound_CaseCancelation_Object.FailedRecordsSupplier wrongSupplierStatus = new Inbound_CaseCancelation_Object.FailedRecordsSupplier();
        Inbound_CaseCancelation_Object.FailedRecordsStatus failedRecStatus = new Inbound_CaseCancelation_Object.FailedRecordsStatus();
        Inbound_CaseCancelation_Object.FailedRecordsCustomerExchange failedRecCustomerExchange = new Inbound_CaseCancelation_Object.FailedRecordsCustomerExchange();

        List<Id> caseIdsToReject = new List<Id>();
        Set<String> failedStatusCasesSet = new Set<String>();
        Set<String> NotMatchingSupplierCasesSet = new Set<String>();
        Set<String> failedCustomerExchangeCasesSet = new Set<String>();
        Set<String> relevantRecordTypeNameSet = new Set<String>{'Mobility', 'End_Deal'};
        Set<String> relevantCaseStatusSet = new Set<String>{'In Review', 'In Process','On Hold'};
        Map<Id, Case> caseIdToCaseMap = new Map<Id, Case>();
        Set<String> queriedCaseNumbers = new Set<String>();
        // NEW: collect succeeded case numbers
        Set<String> succeededCaseNumbersSet = new Set<String>();

        Integer failedStatusRecCounter = 0;
        Integer failedCustomerExchangeRecCounter = 0;
        Integer WrongSupplierCounter = 0;

        for (Case cs : [SELECT Id, Comments__c, CaseNumber, CreatedById, Record_Type_Name__c, Status, StatusReason__c, Supplier__c, Power_of_Attorney__c, Mobility_Due_Customer_Exchange__c, End_Deal_Initiated_Completed__c, 
                        Customer_exchange_or_Contract_Terminatio__c
                        FROM Case 
                        WHERE CaseNumber IN: caseIdsSet]){
            caseIdToCaseMap.put(cs.Id, cs);
            queriedCaseNumbers.add(cs.CaseNumber);
        }
     /*   if(caseIdToCaseMap.isEmpty()){
            throw new BadRequestValuesException(system.label.caseCancelationRest_BadSupplierError);
        }*/

        for (String inputCaseNumber : caseIdsSet) {
            if (!queriedCaseNumbers.contains(inputCaseNumber)) {
                WrongSupplierCounter++;
                NotMatchingSupplierCasesSet.add(inputCaseNumber); 
            }
        }

        for (Case cs : caseIdToCaseMap.values()) {
            if (!(relevantCaseStatusSet.contains(cs.Status) || (cs.Status == 'Approved' && relevantRecordTypeNameSet.contains(cs.Record_Type_Name__c)) )){
                failedStatusRecCounter ++;
                failedStatusCasesSet.add(cs.CaseNumber);
                continue;
            }
            if (cs.End_Deal_Initiated_Completed__c == true || cs.CreatedById == System.Label.PELE_Automation_ID || cs.Customer_exchange_or_Contract_Terminatio__c == true){
                failedCustomerExchangeRecCounter ++;
                failedRecCustomerExchange.caseNumbers.add(cs.CaseNumber);
                continue;
            }
            // Success path
            caseIdsToReject.add(cs.Id);
            succeededCaseNumbersSet.add(cs.CaseNumber);
        }

        if(!caseIdsToReject.isEmpty()){
            Database.executeBatch(new CaseReject_Batch(caseIdsToReject), 200);
        }

        if (!succeededCaseNumbersSet.isEmpty()) {
            resp.succeededRecords = succeededCaseNumbersSet.size();
            resp.succeededCaseNumbers = new List<String>(succeededCaseNumbersSet);
            resp.status = resp.succeededRecords + ' records succeeded.';
        }

        if (failedStatusRecCounter > 0) {
            failedRecStatus.failedRecordsAmount = failedStatusRecCounter;
            failedRecStatus.caseNumbers = failedStatusCasesSet;
            resp.FailedRecordsStatus = failedRecStatus;
        }
        if (failedCustomerExchangeRecCounter > 0) {
            failedRecCustomerExchange.failedRecordsAmount = failedCustomerExchangeRecCounter;
            failedRecCustomerExchange.caseNumbers = failedCustomerExchangeCasesSet;
            resp.FailedRecordsCustomerExchange = failedRecCustomerExchange;
        }
        if (WrongSupplierCounter > 0) {
            wrongSupplierStatus.failedRecordsAmount = WrongSupplierCounter;
            wrongSupplierStatus.caseNumbers = NotMatchingSupplierCasesSet;
            resp.FailedRecordsSupplier = wrongSupplierStatus;
        }



        return resp;
    }

    private class BadRequestValuesException extends Exception{}
}