/* To schedule from Dev Console:
String cronExp = '0 30 10 * * ?';
String cronExp1 = '0 0 14 * * ?';
String cronExp2 = '0 30 23 * * ?';
String cronExp3 = '0 0 11 * * ?';
String cronExp4 = '0 30 5 * * ?';
String jobID = System.schedule('RerunS2ofRequests_10:30', cronExp, new QueueFlowsRunTime_Sched());
String jobID1 = System.schedule('RerunS2ofRequests_14:00', cronExp1, new QueueFlowsRunTime_Sched());
String jobID2 = System.schedule('RerunS2ofRequests_23:30', cronExp2, new QueueFlowsRunTime_Sched());
String jobID3 = System.schedule('ReqStuckDataSubmittedSuccessfully_11:00', cronExp3, new QueueFlowsRunTime_Sched());
String jobID4 = System.schedule('RerunForFixedMeters_5:30', cronExp4, new QueueFlowsRunTime_Sched());
*/ 
public with sharing class QueueFlowsRunTime_Sched implements Schedulable{

    public void execute(SchedulableContext SC){
        Set<String> rerunS2ofRequestsNamesSet = new Set<String>{'RerunS2ofRequests_10:30', 'RerunS2ofRequests_14:00', 'RerunS2ofRequests_23:30', 'NameForTest'};
        Set<String> reqStuckDataSubmittedSuccessfullyNamesSet = new Set<String>{'ReqStuckDataSubmittedSuccessfully_11:00', 'NameForTest'};
        Set<String> rerunForFixedMetersNamesSet = new Set<String>{'RerunForFixedMeters_5:30', 'NameForTest'};

        System.debug('##sc.getTriggerId()==> ' + sc.getTriggerId());
        CronTrigger ct = [SELECT CronJobDetail.Name FROM CronTrigger WHERE Id =: sc.getTriggerId()];
        String cronJobName = ct.CronJobDetail.Name;

        if (rerunS2ofRequestsNamesSet.contains(cronJobName)) {
            System.enqueueJob(new RerunStuckRequestsForInterfaces_Queue('RerunS2ofRequests'));
        }
        if (reqStuckDataSubmittedSuccessfullyNamesSet.contains(cronJobName)) {
            System.enqueueJob(new RerunStuckRequestsForInterfaces_Queue('ReqStuckDataSubmittedSuccessfully'));
        }
        if (rerunForFixedMetersNamesSet.contains(cronJobName)) {
            System.enqueueJob(new RerunForFixedMeters_Queue());
        }
    } 
}