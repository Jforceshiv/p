import { LightningElement,api,track,wire } from 'lwc';
import getAccountDetails from '@salesforce/apex/AccountButtonActionHandler.getAccountDetails';

export default class AccountAccountDetailsLwc extends LightningElement {
    @api recordId;
    @track accData;

    @wire(getAccountDetails, {recordId : '$recordId' })
    accData({data,error}){
        //console.log('account record Id : '+this.recordId);
        if(data){
            this.accData=data;
           // console.log('account data-->'+this.accData);
        }else if(error){
            console.log(error);
            console.log(error.message);
        }
    }
}