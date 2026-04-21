/**
 * @description       : 
 * @author            : @BK
 * @group             : 
 * @last modified on  : 14-04-2025
 * @last modified by  : @BK
**/
public without sharing class CompareStrings {
    public class Input {
        @InvocableVariable public String string1;
        @InvocableVariable public String string2;
    }

    public class Output {
        Output(Boolean isEqual) {
            areEqual = isEqual;
        }
        @InvocableVariable public Boolean areEqual;
    }

    @InvocableMethod(description='Case-sensitive Compare' label='Case-Sensitive Compare') 
    public static Output[] compareTwo(Input[] values) {
        Output[] outputs = new Output[0];
        for(Input value: values) {
            outputs.add(
            new Output(
                value.string1 == null && value.string2 == null ||
                value.string1 != null && value.string1.equals(value.string2)
            ));
        }
        return outputs;
    }
}