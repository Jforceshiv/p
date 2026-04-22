import { LightningElement } from 'lwc';

export default class UmassExternalForm extends LightningElement {
    connectedCallback() {
        window.location.replace('https://airtable.com/appMjC4CrAxFZcJVN/pagQrrEFDFo8MxNEW/form');
    }
}