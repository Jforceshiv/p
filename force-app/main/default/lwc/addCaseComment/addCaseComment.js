import { LightningElement, api, track, wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValuesByRecordType } from 'lightning/uiObjectInfoApi';
import CASE_OBJECT from '@salesforce/schema/Case';

export default class AddCaseComment extends LightningElement {
    @api caseRecordTypeId;
    @track adminCategoryOptions = [];
    @track adminSubcategoryOptions = [];
    @track adminSubSubcategoryOptions = [];
    @track allPicklistValues = {};
    @track allSubPicklistValues = {};
    @track dependentOptionsMap = {};
    @track dependentSubOptionsMap = {};
    @api selectedSubSubcategory = '';
    @api selectedSubcategory = '';
    @api selectedCategory = '';
    @api defaultCategory = '';
    @api defaultSubcategory = '';
    @api defaultSubSubcategory = '';
    @api isSubCategoryOptionsExists = false;
    @api isSubSubCategoryOptionsExists = false;

    @wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    objectInfo;

    @wire(getPicklistValuesByRecordType, {
        objectApiName: CASE_OBJECT,
        recordTypeId: '$caseRecordTypeId'
    })
    picklistValuesHandler({ data, error }) {
        if (data) {
            // Get controlling and dependent picklist data
            const categoryData = data.picklistFieldValues.Category__c;
            const subcategoryData = data.picklistFieldValues.Sub_Category__c;
            const subSubcategoryData = data.picklistFieldValues.Admin_Sub_Sub_Category__c;

            this.adminCategoryOptions = categoryData.values;
            this.allPicklistValues = subcategoryData.controllerValues; // key mapping for controlling values
            this.dependentOptionsMap = subcategoryData.values; // full dependent picklist values
            this.allSubPicklistValues = subSubcategoryData.controllerValues;
            this.dependentSubOptionsMap = subSubcategoryData.values;

            this.preLoadDefaults();
        } else if (error) {
            console.error(error);
        }
    }

    get isSubcategoryVisible() {
        this.isSubCategoryOptionsExists = false;
        if(this.adminSubcategoryOptions.length > 0) {
            this.isSubCategoryOptionsExists = true;
            return true;
        }
        return false;
    }

    get isSubSubCategoryVisible() {
        this.isSubSubCategoryOptionsExists = false;
        if(this.adminSubSubcategoryOptions.length > 0) {
            this.isSubSubCategoryOptionsExists = true;
            return true;
        }
        return false;
    }

    handleCategoryChange(event) {
        this.selectedCategory = event.detail.value;
        this.selectedSubcategory = '';
        this.defaultCategory = ''; // Clear default category when category changes
        this.defaultSubcategory = '';
        this.filterDependentValues();
    }

    handleSubcategoryChange(event) {
        this.selectedSubcategory = event.detail.value;
        this.selectedSubSubcategory = '';
        this.defaultSubSubcategory = '';
        this.filterDependentSubValues();
    }

    filterDependentValues() {
        this.adminSubcategoryOptions = [];

        if (this.selectedCategory) {
            const key = this.allPicklistValues[this.selectedCategory];

            this.adminSubcategoryOptions = this.dependentOptionsMap
                .filter(opt => opt.validFor.includes(key))
                .map(opt => ({ label: opt.label, value: opt.value }));

            
            // Reset sub-subcategory options when category changes
            this.adminSubSubcategoryOptions = [];
            this.selectedSubSubcategory = '';
            this.defaultSubSubcategory = '';
            this.filterDependentSubValues();
        }
    }

    preLoadDefaults() {
        // Ensure picklist data is present
        if (!this.adminCategoryOptions || this.adminCategoryOptions.length === 0) {
            return;
        }

        // Validate and apply default Category
        if (this.defaultCategory && this.adminCategoryOptions.some(opt => opt.value === this.defaultCategory)) {
            this.selectedCategory = this.defaultCategory;
            this.filterDependentValues(); // populates adminSubcategoryOptions
        } else {
            return; // no valid default category to derive dependent defaults from
        }

        // Validate and apply default Subcategory
        if (this.defaultSubcategory && this.adminSubcategoryOptions.some(opt => opt.value === this.defaultSubcategory)) {
            this.selectedSubcategory = this.defaultSubcategory;
            this.filterDependentSubValues(); // populates adminSubSubcategoryOptions
        }

        // Validate and apply default Sub-Subcategory
        if (this.defaultSubSubcategory && this.adminSubSubcategoryOptions.some(opt => opt.value === this.defaultSubSubcategory)) {
            this.selectedSubSubcategory = this.defaultSubSubcategory;
        }
    }

    handleSubSubcategoryChange(event) {
        this.selectedSubSubcategory = event.detail.value;
        this.defaultSubSubcategory = ''; // Clear default sub-subcategory when it changes
    }

    filterDependentSubValues() {
        this.adminSubSubcategoryOptions = [];

        if (this.selectedSubcategory) {
            const key = this.allSubPicklistValues[this.selectedSubcategory];

            this.adminSubSubcategoryOptions = this.dependentSubOptionsMap
                .filter(opt => opt.validFor.includes(key))
                .map(opt => ({ label: opt.label, value: opt.value }));
        }
    }

}