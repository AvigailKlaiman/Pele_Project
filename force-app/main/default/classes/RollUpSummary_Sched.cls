public with sharing class RollUpSummary_Sched implements Schedulable{

    public void execute(SchedulableContext SC) {
        
        for(AggregateResult ar: [SELECT SourceObject__c FROM Roll_Up_Summary_Settings__c GROUP BY SourceObject__c]){
            Id highPriorityJobId = Database.executeBatch(new RollUpSummaryParentBatch(String.valueOf(ar.get('SourceObject__c'))));
        }
    }
}