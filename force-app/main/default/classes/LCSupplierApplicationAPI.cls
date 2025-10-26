/* Request body example:
{
    "typeOfRequest": "IEC",
    "requestType": "mobility",
    "settlementId": "a0T5r000000zulMEAQ",
    "applicationId": "",
    "records": "{\"data\":[{\"Customer\":\"דנה טסט\",\"CustomerType\":\"כללי\",\"ID\":500988829,\"CaseID\":\"1234\",\"ShortNumber\":\"600803\",\"StartDate\":\"01/02/2024\",\"ContactFirstName\":\"בני\",\"ContactLastName\":\"יישראל\",\"ContactID\":989873328,\"ContactCell\":\"0508553001\",\"ContactEmail\":\"Avij@noga.com.invalid\"}]}"
}*/

@RestResource(urlMapping='/supplierApplication/*')
global with sharing class LCSupplierApplicationAPI {
    
    @HttpPost
    global static String createCase(String typeOfRequest, String requestType, String settlementId, String applicationId, String records) { 
       // IP restriction logic
       // List<String> allowedIps = new List<String>{'165.85.58.94','165.85.58.10','51.84.132.49','51.17.141.132'}; 
        Boolean isTrustIPRange = false; 
        String startIP;
        String endIP;
        String sourceIp = RestContext.request.remoteAddress;
        List<Custom_IP_Range__mdt> customIPrangesMDTlst = [ SELECT Start_IP_address__c, End_IP_Address__c 
                                                            FROM Custom_IP_Range__mdt 
                                                            WHERE Is_Active__c = true];
        if(customIPrangesMDTlst != null){
            for(Custom_IP_Range__mdt cip : customIPrangesMDTlst){
                startIP = cip.Start_IP_address__c;
                endIP = cip.End_IP_Address__c;
                isTrustIPRange = isIpInRange(sourceIp,startIP,endIP);
                if(isTrustIPRange){
                    break;
                }
            }
        }
        RestResponse res = RestContext.response;
        if (!isTrustIPRange) {
            res.statusCode = 403;
            LCResponse.LCResponseAPI respAPI = new LCResponse.LCResponseAPI(false, 'IP not allowed');
            return JSON.serializePretty(respAPI);
        }
        String applicationName;
        LCResponse.LCResponseAPI respAPI;
        LCSupplierApplicationFormController ctrl = new LCSupplierApplicationFormController();
        if(String.isEmpty(applicationId)){
            try{
                LCSupplierApplicationFormUtils.validateTypeOfRequest(typeOfRequest);
                Supplier_Application__c application = LCSupplierApplicationFormService.getInstance(requestType).prepareApplication(settlementId);
                applicationId = application.Id;
                System.debug('##applicationAPI==> ' + application);
                System.debug('##application.Name==> ' + application.Name);
                Supplier_Application__c thisSuppApp = [SELECT Id, Name,Supplier__c FROM Supplier_Application__c WHERE Id =: applicationId];
                applicationName = thisSuppApp.Name;
                System.debug('##thisSuppApp.Name==> ' + thisSuppApp.Name);
            } catch (LCSupplierApplicationFormUtils.LCSupplierApplicationFormSettlementException e) {
                respAPI = new LCResponse.LCResponseAPI(false, e.getMessage());
                return JSON.serializePretty(respAPI);
           }catch (LCSupplierApplicationFormUtils.LCSupplierApplicationFormException e) {
                respAPI = new LCResponse.LCResponseAPI(false, e.getMessage());
                return JSON.serializePretty(respAPI);
            }catch (LCSupplierApplicationFormUtils.LCSupplierApplicationFormReqTypeException e) {
                respAPI = new LCResponse.LCResponseAPI(false, e.getMessage());
                return JSON.serializePretty(respAPI);
           } catch (LCSupplierApplicationFormUtils.LCSupplierApplicationFormTypeOfRequestException e) {
                respAPI = new LCResponse.LCResponseAPI(false, e.getMessage());
                return JSON.serializePretty(respAPI);
            } catch (Exception e) {
                respAPI = new LCResponse.LCResponseAPI(false, 'Unknown error occurred: ' + e.getMessage());
                return JSON.serializePretty(respAPI);
            }
        }
            try {
                    Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(records);
                    System.debug('***m ==> ' + m);
                    List<Object> a = (List<Object>) m.get('data');
                    LCResponse resp = ctrl.submitRecord(requestType, applicationId, typeOfRequest, a);
                    resp.responseObj = applicationName;
                    System.debug('##resp ==> ' + resp);
                    return JSON.serializePretty(resp);
                } catch (JSONException e) {
                    System.debug('JSON parsing error: ' + e.getMessage());
                    return 'Invalid records format: ' + e.getMessage();
                } catch (Exception e) {
                    System.debug('Unexpected error in submitRecord: ' + e.getMessage());
                    return 'Failed to process records: ' + e.getMessage();
                }
        }
    
       private static Boolean isIpInRange(String currentIP, String startIP, String endIP) {
        List<String> ipAddress = currentIP.split('\\.');
        List<String> startParts = startIP.split('\\.');
        List<String> endParts = endIP.split('\\.');
        Long sourceIPNum = 0, startNum = 0, endNum = 0;
        for(Integer i = 0; i < 4; i++) {
            sourceIPNum = sourceIPNum * 256 + Integer.valueOf(ipAddress[i]);
            System.debug(sourceIPNum);
            startNum = startNum * 256 + Integer.valueOf(startParts[i]);
            System.debug(startNum);
            endNum = endNum * 256 + Integer.valueOf(endParts[i]);
            System.debug(endNum);
        }
        
        if(sourceIPNum >= startNum && sourceIPNum <= endNum){
            return true;
        }
        return false;
    }
}