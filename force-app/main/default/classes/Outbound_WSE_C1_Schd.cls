global with sharing class Outbound_WSE_C1_Schd implements Schedulable, Database.AllowsCallouts{

    global void execute(SchedulableContext SC) { 
        System.enqueueJob(new Outbound_WSE_C1());
    }
}