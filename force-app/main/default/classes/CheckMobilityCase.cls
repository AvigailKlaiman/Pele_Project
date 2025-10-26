public class CheckMobilityCase {

    // Define the input class
    public class CaseProcessorInput {
        @InvocableVariable(required=true)
        public Id caseId;
    }

    // Define the invocable method
    @InvocableMethod(label='Process Case' description='Processes a single Case record')
    public static void processCase(List<CaseProcessorInput> inputList) {
        // Ensure there is at least one input
        if (inputList.isEmpty()) {
            return;
        }

        // Get the first input (assuming only one input is provided)
        CaseProcessorInput input = inputList[0];

        // Query the Case record based on the provided Id
        Case cs = [SELECT Id, POA_Sign_Date__c, Customer_Contract__r.POASignatureDateTime__c, Status , StatusReason__c  FROM Case WHERE Id = :input.caseId LIMIT 1];

        // Perform actions on the retrieved Case record
        // Example action: Update the status of the case
        if (cs.POA_Sign_Date__c == cs.Customer_Contract__r.POASignatureDateTime__c) {
                System.debug('##On_if1==> ' + cs.Comments__c);
                cs.Status = 'In Review';
                cs.StatusReason__c = 'Signed with two suppliers at the same date';
        }

        // Update the case
        update cs;
    }
}