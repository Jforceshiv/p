import { LightningElement,api } from 'lwc';

export default class AdditionalPaymentGenerate extends LightningElement {
    @api FirstName;
    @api MiddleName;
    @api LastName;
}