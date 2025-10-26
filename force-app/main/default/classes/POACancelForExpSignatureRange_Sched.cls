//!important : this class not in used, replaced by POACancelForExpSignatureRange_Batch

public with sharing class POACancelForExpSignatureRange_Sched implements Schedulable{

    public void execute(SchedulableContext SC){
        System.enqueueJob(new POACancelForExpSignatureRange_Queue());
    }
    
}