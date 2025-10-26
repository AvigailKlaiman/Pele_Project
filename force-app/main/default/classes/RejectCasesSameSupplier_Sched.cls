public with sharing class RejectCasesSameSupplier_Sched implements Schedulable{

    public void execute(SchedulableContext SC){
        System.enqueueJob(new RejectCasesSameSupplier_Queue());
    }
}