global class Outbound_OPSWAT_Sched implements Schedulable, Database.AllowsCallouts{

    public ContentVersion cv;
    public Id contDocId;
    public Integer counter;

    public Outbound_OPSWAT_Sched(ContentVersion cv, Id contDocId, Integer counter){
        this.cv = cv; 
        this.contDocId = contDocId;
        this.counter = counter;
    }

    global void execute(SchedulableContext SC) {
        // Outbound_OPSWAT opswat = new Outbound_OPSWAT();
        // opswat.scanFile(cv, contDocId, counter);
        System.enqueueJob(new Outbound_OPSWAT(cv, contDocId, counter));
    }
}