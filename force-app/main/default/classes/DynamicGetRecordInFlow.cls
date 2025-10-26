public without sharing class DynamicGetRecordInFlow {
   /**
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Ester Zargari          <ezargari@deloitte.co.il>
        * @created          26-06-2022
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */

    @InvocableMethod(label='Dynamic Get Record' description='Get record dynamic')
    public static List<FlowOutputs> getRecordId(List<FlowInputs> request){
        List<DynamicGetRecordInFlow.FlowOutputs> results = new List<DynamicGetRecordInFlow.FlowOutputs>();
        List<String> recordIds = new List<String>();
        FlowOutputs outParams = new FlowOutputs();
        try {
            String query = 'SELECT Id FROM '+ request[0].objectName;
            query += ' WHERE '+request[0].whereClous;
            System.debug('****query ==> '+query);
        List<SObject> dynamicRecord = Database.query(query);
        System.debug('****dynamicRecord ==> '+dynamicRecord);
        if(dynamicRecord.size() >0 ){
            for(SObject obj : dynamicRecord){
                recordIds.add(obj.Id);
            }
            outParams.recordId = recordIds;
        }
        results.add(outParams);
        return results;
        } catch (Exception e) {
            outParams.error = e.getMessage();
            results.add(outParams);
            return results;
        }
        
    }


     //input details that comes to apex from flow
     public class FlowInputs{

        @InvocableVariable(label='Object Name' description='' required=true)
        public String objectName;
        @InvocableVariable(label='where Clous' description='' required=true)
        public String whereClous;

    }

    //output details which goes from apex to flow
    public class FlowOutputs{
        
        @InvocableVariable
        public List<String> recordId;        
        
        @InvocableVariable
        public String error;   

    }
}