//import { LightningElement, api, track, wire } from 'lwc';
import {LightningElement, api} from 'lwc'

export default class AdditionalPaymentGenrator extends LightningElement {
    @api firstName;
    @api middleName;
    @api lastName;
}