import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class FlowListViewRedirect extends NavigationMixin(LightningElement) {

    @api objectApiName;
    @api listViewApiName; // optional

    connectedCallback() {
        const viewName = this.listViewApiName ? this.listViewApiName : 'Recent';

        try {
            this[NavigationMixin.Navigate]({
                type: 'standard__objectPage',
                attributes: {
                    objectApiName: this.objectApiName,
                    actionName: 'list'
                },
                state: {
                    filterName: viewName
                }
            });
        } catch (error) {
            // Fallback for community (especially LWR sites)
            this.fallbackRedirect(viewName);
        }
    }

    fallbackRedirect(viewName) {
        const basePath = window.location.pathname.includes('/s/') ? '/s' : '';
        window.location.href = `${basePath}/lightning/o/${this.objectApiName}/list?filterName=${viewName}`;
    }
}