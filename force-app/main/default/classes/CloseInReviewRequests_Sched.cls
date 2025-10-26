//!important : this class not in used, replaced by CloseInReviewRequests_Batch

public with sharing class CloseInReviewRequests_Sched implements Schedulable{

    public void execute(SchedulableContext SC) {
        System.enqueueJob(new CloseInReviewRequestsQueueable());
        System.debug('CloseInReviewRequests scheduled');
    }
 }