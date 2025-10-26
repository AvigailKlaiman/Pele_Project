public with sharing class Outbound_WSE_C1_Object {

    public with sharing class FullRequest{ 
        public String base64{get;set;}
        public String documentName{get;set;}
        public String contactName{get;set;}
        public String contactMeans{get;set;}
        public String contactOTPMeans{get;set;}
        public String redirectUrl{get;set;}
        public Integer cordinateType{get;set;}
        public Integer signatureType{get;set;}
        public String user{get;set;}
        public String password{get;set;}
        public List<Outbound_WSE_C1_Object.Fields> fields = new List<Outbound_WSE_C1_Object.Fields>();
    }

    public with sharing class Fields{
        public String name{get;set;}
        public Integer type{get;set;}
        public Integer page{get;set;}
        public Decimal x{get;set;}
        public Decimal y{get;set;}
        public Decimal width{get;set;}
        public Decimal height{get;set;}
    } 
}