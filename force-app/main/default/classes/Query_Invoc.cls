public without sharing class Query_Invoc {

    /**
        * ─────────────────────────────────────────────────────────────────────────────────────────────┐
        * Method gets the following input: - Object API - Searched field API - Value of the searched field 
        * Returns: Id of record that was found
        * ──────────────────────────────────────────────────────────────────────────────────────────────
        * @author           Yulia Liberman          <yliberman@deloitte.co.il>
        * @created          06-04-2021
        * @modifiedBy       
        * @modifiedIn          
        * ─────────────────────────────────────────────────────────────────────────────────────────────┘
    */
    
        @InvocableMethod(label='SOQL Query' description='Query salesforce objects')
        public static List<FlowOutputs> invoke(List<FlowInputs> request){
            List<Query_Invoc.FlowOutputs> results = new List<Query_Invoc.FlowOutputs>();
            FlowOutputs outParams = new FlowOutputs();
            String searchquery = request[0].queryString;

            System.debug('searchquery: '+searchquery);
            try{
                List<sObject> sobjList = Database.query(searchquery);
                if(sobjList.size() > 0){                    
                    List<sObject> objList = new List<sObject>();
                    for (SObject rec : sobjList) {                     
                        objList.add(rec);                  
                    }
                    outParams.objList = objList;
                    results.add(outParams);
                }
                return results;
            } catch(Exception e){
                outParams.error = e.getMessage();
                results.add(outParams);
                return results;
            }        
        }
    
        //input details that comes to apex from flow
        public class FlowInputs{

            @InvocableVariable(label='SOQL Query' description='' required=true)
            public String queryString;

        }
    
        //output details which goes from apex to flow
        public class FlowOutputs{
            
            @InvocableVariable
            public List<sObject> objList;        
            
            @InvocableVariable
            public String error;   

        }
    }