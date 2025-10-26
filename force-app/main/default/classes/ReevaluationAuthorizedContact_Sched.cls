public with sharing class ReevaluationAuthorizedContact_Sched implements Schedulable{

    public void execute(SchedulableContext SC){
        System.enqueueJob(new ReevaluationAuthorizedContact_Queue());
    }
}