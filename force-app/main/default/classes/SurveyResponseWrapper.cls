/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 04-03-2026
 * @last modified by  : @BK
**/
public class SurveyResponseWrapper {

    public String respondentId;
    public String course;
    public List<ResponseWrapper> responses;

    public class ResponseWrapper {
        public String formItemId;
        public Integer ratingValue;
        public String textResponse;
        public String selectedOption;
        public String selectedOptions;
    }
}