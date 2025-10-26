/*
Task: R-02785
Last Modified By: Avigail Klaiman
Last Modified Date: 06/08/2025
Created By: Avigail Klaiman
*/
public with sharing class InvocableApproveMobilityProcess {

    @InvocableMethod(label='Execute Approval Process' description='Processes Mobility Request Cases by rejecting due to supplier and approving valid cases, updating all records via DML')
    public static void processCases(List<FlowInput> flowInput) {
      
        if(flowInput != null && flowInput[0].CaseList != null ) {
        
        // step 1: Rejecte Requests Due To Supplier
        List<Case> casesAfterSupplierRejection = CaseApproveMobilityProcess_Helper.rejectRequestsDueToSupplier(flowInput[0].CaseList);
        System.debug('Cases after supplier rejection: ' + casesAfterSupplierRejection.size());
        
        // step 2: Approve Requests
        CaseApproveMobilityProcess_Helper.ApproveRequestsAndRpms(casesAfterSupplierRejection);
        System.debug('Cases approved: ' + CaseApproveMobilityProcess_Helper.casesToUpdateMap.size());
       
        // step 3:DML performances
        CaseApproveMobilityProcess_Helper.DMLPerformances();
        System.debug('DML operations completed');
    }
}

    public class FlowInput {
        @InvocableVariable(label='Case List' description='Collection of Mobility Request Cases to process' required=false)
        public List<Case> CaseList;

      
    }
}