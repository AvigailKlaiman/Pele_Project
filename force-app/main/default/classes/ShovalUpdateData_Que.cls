/* 
    * @author         Andrei Trakhtenberg   <atrakhtenberg@deloitte.co.il> 
    * @created        20-01-2021    
*/ 
public with sharing class ShovalUpdateData_Que implements Queueable, Database.AllowsCallouts{

    Map<Id, Case> caseMap = new Map<Id, Case>();
    Map<Id, List<Request_Per_Meter__c>> caseIdToRMPListMap = new Map<Id, List<Request_Per_Meter__c>>();

    public ShovalUpdateData_Que(Map<Id, List<Request_Per_Meter__c>> caseIdToRMPListMap) {
        System.debug('@@@@@@@caseIdToRMPListMap: ' + caseIdToRMPListMap);
        this.caseIdToRMPListMap = caseIdToRMPListMap;
        for(Case cas : [SELECT Id, CaseNumber, Record_Type_Name__c, Status, Supplier_in_Settlement__r.Supplier__r.ID_BN__c, 
                        Deal_Start_Date__c, Contract_Number__c, Contact_Id__c, Identification_Number__c, Supplier_in_Settlement__r.Hanam_ID__c 
                        FROM Case 
                        WHERE Id IN: caseIdToRMPListMap.keySet()]){
            caseMap.put(cas.Id, cas);
        }
    }

    public void execute(QueueableContext qc){
        Outbound_ShovalUpsertData.CasesReq_element casesReq = new Outbound_ShovalUpsertData.CasesReq_element();
        Outbound_ShovalUpsertData.HTTPS_Port req = new Outbound_ShovalUpsertData.HTTPS_Port(); 
        Outbound_ShovalUpsertData.Cases_element[] res = new List<Outbound_ShovalUpsertData.Cases_element>();
        Outbound_ShovalUpsertData.CaseReq_element[] casesReqList = new List<Outbound_ShovalUpsertData.CaseReq_element>();

        for(Id caseId : caseIdToRMPListMap.keySet()){  
            List<Outbound_ShovalUpsertData.MoneReq_element> moneReqElementList = new List<Outbound_ShovalUpsertData.MoneReq_element>();
            for(Request_Per_Meter__c rpm : caseIdToRMPListMap.get(caseId)){
                Outbound_ShovalUpsertData.MoneReq_element moneReqElement = new Outbound_ShovalUpsertData.MoneReq_element();
                moneReqElement.DeviceCategory = rpm.Meter_Code__c;
                moneReqElement.DeviceSerial = rpm.Short_Number__c;
                moneReqElementList.add(moneReqElement);
            }
            casesReqList.add(createCaseReqElement(caseId, moneReqElementList));
        }
        System.debug('@@@@@@@casesReqList: ' + casesReqList);
        casesReq.CaseReq = casesReqList;
        res = req.ChangeOfSupplierRequest_Bulk_In(casesReq);
    }

    private Outbound_ShovalUpsertData.CaseReq_element createCaseReqElement(Id caseId, List<Outbound_ShovalUpsertData.MoneReq_element> moneReqElementList){
        Case cs = caseMap.get(caseId);
        Outbound_ShovalUpsertData.MonimReq_element MonimReq = new Outbound_ShovalUpsertData.MonimReq_element();
        Outbound_ShovalUpsertData.CaseReq_element caseReqElement = new Outbound_ShovalUpsertData.CaseReq_element();      

        caseReqElement.RequestID = cs.CaseNumber;
        caseReqElement.RequestType = cs.Record_Type_Name__c == 'Information' ? 'A' : 'B';
        caseReqElement.RequestCategory = cs.Record_Type_Name__c == 'Information' ? '' : cs.Status == 'Approved' ? '2' : cs.Status == 'In Process' ? '1' : '3'; //'In Process', 'Approved', 'Close'
        caseReqElement.ContractAccountNumber = cs.Contract_Number__c;
        //caseReqElement.BPID = cs.Contact_Id__c;
        caseReqElement.BPID = cs.Identification_Number__c;
        //caseReqElement.SupplierID = cs.Supplier_in_Settlement__r.Supplier__r.ID_BN__c;
        caseReqElement.SupplierID = cs.Record_Type_Name__c == 'End_Deal' ? 'IECIL' : cs.Supplier_in_Settlement__r.Hanam_ID__c;

        if(cs.Deal_Start_Date__c != null ){
            String day = String.valueOf(cs.Deal_Start_Date__c.day()).leftPad(2, '0');
            String month = String.valueOf(cs.Deal_Start_Date__c.month()).leftPad(2, '0');
            String year = String.valueOf(cs.Deal_Start_Date__c.year());
            caseReqElement.StartDate = day+month+year;
        } else {
            caseReqElement.StartDate = '';
        }
        MonimReq.MoneReq = moneReqElementList;
        caseReqElement.MonimReq = MonimReq;
        
        return caseReqElement;

    }
}