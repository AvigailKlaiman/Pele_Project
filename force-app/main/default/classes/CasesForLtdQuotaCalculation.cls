/* 
    * @author         Andrei Trakhtenberg   <atrakhtenberg@deloitte.co.il> 
    * @created        11-01-2021    
*/ 
public with sharing class CasesForLtdQuotaCalculation {


        /** 
        * ────────────────────────────────────────────────────────────────────────────┐ 
        * Method is called from flow and executes Batch that checks quota 
        * 
        * 
        * ─────────────────────────────────────────────────────────────────────────── 
        * @author           Andrei Trakhtenberg   <atrakhtenberg@deloitte.co.il> 
        * @created          11-01-2021    
        * ────────────────────────────────────────────────────────────────────────────┘ 
    */ 

    @InvocableMethod(label='CasesForLtdQuotaCalculation' description='Update Cases Status StatusReason')
    public static void updateCaseStatusReason(){

        Id batchJobId = Database.executeBatch(new CasesForLtdQuotaCalculationBatch());

    }
}