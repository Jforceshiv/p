import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import getFormHeader from '@salesforce/apex/FormItemManagerController.getFormHeader';
import getFormItems  from '@salesforce/apex/FormItemManagerController.getFormItems';
import saveAll       from '@salesforce/apex/FormItemManagerController.saveAll';

const ITEM_TYPES    = ['Radio', 'Checkbox', 'Text', 'Rating'];
const HAS_OPTIONS   = new Set(['Radio', 'Checkbox']);
const HAS_RATING    = new Set(['Rating']);

let _uid = 0;
const uid = () => `new_${++_uid}_${Date.now()}`;

export default class FormItemManager extends LightningElement {
    @api recordId;

    @track formHeader        = null;
    @track items             = [];
    @track isSaving          = false;
    @track isLoading         = true;
    @track showRevertConfirm = false;

    _deletedItemIds    = [];
    _deletedOptionIds  = [];
    _lastSavedData     = [];
    _wiredItemsResult;
    _wiredHeaderResult;

    // drag state
    _dragKey       = null;
    _dragOverKey   = null;

    // ─── Wire: Form Header ────────────────────────────────────────────────────
    @wire(getFormHeader, { formId: '$recordId' })
    wiredHeader(result) {
        this._wiredHeaderResult = result;
        if (result.data)  this.formHeader = result.data;
        if (result.error) this._toast('Error loading form', result.error.body?.message, 'error');
    }

    // ─── Wire: Form Items ─────────────────────────────────────────────────────
    @wire(getFormItems, { formId: '$recordId' })
    wiredItems(result) {
        this._wiredItemsResult = result;
        this.isLoading = false;
        if (result.data) {
            this._lastSavedData    = result.data;
            this.items             = result.data.map(i => this._hydrate(i));
            this._deletedItemIds   = [];
            this._deletedOptionIds = [];
        }
        if (result.error) this._toast('Error loading items', result.error.body?.message, 'error');
    }

    // ─── Hydrate ──────────────────────────────────────────────────────────────
    _hydrate(raw) {
        return {
            ...raw,
            _key       : raw.itemId || uid(),
            options    : (raw.options || []).map(o => ({ ...o, _key: o.optionId || uid() })),
            _expanded  : true,
            _dirty     : false,
        };
    }

    // ─── Add Question ─────────────────────────────────────────────────────────
    handleAddQuestion() {
        const newItem = {
            itemId       : uid(),
            formId       : this.recordId,
            displayOrder : this.items.length + 1,
            isRequired   : false,
            itemType     : 'Radio',
            marks        : null,
            maxRating    : null,
            questionText : '',
            options      : [],
            _key         : uid(),
            _expanded    : true,
            _dirty       : true,
        };
        this.items = [...this.items, newItem];
    }

    // ─── Item events from child ───────────────────────────────────────────────
    handleItemChange(event) {
        const { key, field, value } = event.detail;
        this.items = this.items.map(item => {
            if (item._key !== key) return item;
            const updated = { ...item, [field]: value, _dirty: true };
            // When type changes, clear incompatible data
            if (field === 'itemType') {
                if (!HAS_OPTIONS.has(value)) updated.options = [];
                if (!HAS_RATING.has(value))  updated.maxRating = null;
            }
            return updated;
        });
    }

    handleOptionChange(event) {
        const { itemKey, optKey, field, value } = event.detail;
        this.items = this.items.map(item => {
            if (item._key !== itemKey) return item;
            return {
                ...item,
                _dirty : true,
                options: item.options.map(o =>
                    o._key === optKey ? { ...o, [field]: value } : o
                )
            };
        });
    }

    handleAddOption(event) {
        const { itemKey } = event.detail;
        this.items = this.items.map(item => {
            if (item._key !== itemKey) return item;
            const newOpt = {
                optionId    : uid(),
                formItemId  : item.itemId,
                isCorrect   : false,
                optionText  : '',
                displayOrder: item.options.length + 1,
                _key        : uid(),
            };
            return { ...item, _dirty: true, options: [...item.options, newOpt] };
        });
    }

    handleDeleteOption(event) {
        const { itemKey, optKey, optionId } = event.detail;
        if (optionId && !optionId.startsWith('new_')) {
            this._deletedOptionIds = [...this._deletedOptionIds, optionId];
        }
        this.items = this.items.map(item => {
            if (item._key !== itemKey) return item;
            return {
                ...item,
                _dirty : true,
                options: item.options.filter(o => o._key !== optKey)
                    .map((o, idx) => ({ ...o, displayOrder: idx + 1 }))
            };
        });
    }

    handleDeleteItem(event) {
        const { key, itemId } = event.detail;
        if (itemId && !itemId.startsWith('new_')) {
            this._deletedItemIds = [...this._deletedItemIds, itemId];
        }
        this.items = this.items
            .filter(i => i._key !== key)
            .map((i, idx) => ({ ...i, displayOrder: idx + 1 }));
    }

    handleMoveUp(event) {
        const { key } = event.detail;
        this._swap(key, -1);
    }

    handleMoveDown(event) {
        const { key } = event.detail;
        this._swap(key, 1);
    }

    handleMoveOptionUp(event) {
        const { itemKey, optKey } = event.detail;
        this._swapOption(itemKey, optKey, -1);
    }

    handleMoveOptionDown(event) {
        const { itemKey, optKey } = event.detail;
        this._swapOption(itemKey, optKey, 1);
    }

    handleToggleExpand(event) {
        const { key } = event.detail;
        this.items = this.items.map(i =>
            i._key === key ? { ...i, _expanded: !i._expanded } : i
        );
    }

    _swap(key, direction) {
        const idx = this.items.findIndex(i => i._key === key);
        const swapIdx = idx + direction;
        if (swapIdx < 0 || swapIdx >= this.items.length) return;
        const arr = [...this.items];
        [arr[idx], arr[swapIdx]] = [arr[swapIdx], arr[idx]];
        this.items = arr.map((i, pos) => ({ ...i, displayOrder: pos + 1, _dirty: true }));
    }

    _swapOption(itemKey, optKey, direction) {
        this.items = this.items.map(item => {
            if (item._key !== itemKey) return item;
            const opts = [...item.options];
            const idx = opts.findIndex(o => o._key === optKey);
            const swapIdx = idx + direction;
            if (swapIdx < 0 || swapIdx >= opts.length) return item;
            [opts[idx], opts[swapIdx]] = [opts[swapIdx], opts[idx]];
            return {
                ...item,
                _dirty : true,
                options: opts.map((o, pos) => ({ ...o, displayOrder: pos + 1 }))
            };
        });
    }

    // ─── Save All ─────────────────────────────────────────────────────────────
    async handleSaveAll() {
        // Basic validation
        const invalid = this.items.filter(i => !i.questionText || !i.itemType);
        if (invalid.length) {
            this._toast('Validation Error', 'All questions must have a type and question text.', 'error');
            return;
        }

        this.isSaving = true;
        try {
            const result = await saveAll({
                formId          : this.recordId,
                items           : this._toApexItems(this.items),
                deletedItemIds  : this._deletedItemIds,
                deletedOptionIds: this._deletedOptionIds,
            });

            if (result.success) {
                this._toast('Saved', 'All changes saved successfully.', 'success');
                this._deletedItemIds   = [];
                this._deletedOptionIds = [];
                // Refresh this component's wired data
                await refreshApex(this._wiredItemsResult);
                await refreshApex(this._wiredHeaderResult);
                // Notify the record page so related lists and other components refresh
                notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
            } else {
                this._toast('Save Failed', result.errorMessage, 'error');
            }
        } catch (e) {
            this._toast('Save Failed', e.body?.message || e.message, 'error');
        } finally {
            this.isSaving = false;
        }
    }

    // ─── Drag & Drop (question reorder) ──────────────────────────────────────
    handleDragStart(event) {
        const { key } = event.detail;
        this._dragKey = key;
        // mark dragging item visually
        this.items = this.items.map(i =>
            i._key === key ? { ...i, _dragging: true } : i
        );
    }

    handleDragEnter(event) {
        const { key } = event.detail;
        if (key === this._dragKey) return;
        this._dragOverKey = key;
        this.items = this.items.map(i => ({
            ...i,
            _dragOver: i._key === key
        }));
    }

    handleDragEnd() {
        if (this._dragKey && this._dragOverKey && this._dragKey !== this._dragOverKey) {
            const fromIdx = this.items.findIndex(i => i._key === this._dragKey);
            const toIdx   = this.items.findIndex(i => i._key === this._dragOverKey);
            if (fromIdx !== -1 && toIdx !== -1) {
                const arr = [...this.items];
                const [moved] = arr.splice(fromIdx, 1);
                arr.splice(toIdx, 0, moved);
                this.items = arr.map((i, pos) => ({
                    ...i,
                    displayOrder : pos + 1,
                    _dirty       : true,
                    _dragging    : false,
                    _dragOver    : false,
                }));
            }
        } else {
            // No valid drop — just clean up flags
            this.items = this.items.map(i => ({
                ...i, _dragging: false, _dragOver: false
            }));
        }
        this._dragKey     = null;
        this._dragOverKey = null;
    }

    // ─── Revert ───────────────────────────────────────────────────────────────
    handleRevertClick() {
        this.showRevertConfirm = true;
    }

    handleRevertCancel() {
        this.showRevertConfirm = false;
    }

    handleRevertConfirm() {
        this.items             = this._lastSavedData.map(i => this._hydrate(i));
        this._deletedItemIds   = [];
        this._deletedOptionIds = [];
        this.showRevertConfirm = false;
        this._toast('Reverted', 'All changes have been discarded.', 'info');
    }

    // ─── Helpers ──────────────────────────────────────────────────────────────

    // Strip all client-side fields (_key, _dirty, _dragging, etc.)
    // so Apex only receives the fields matching FormItemWrapper / FormItemOptionWrapper
    _toApexItems(items) {
        return items.map(i => ({
            itemId       : i.itemId,
            formId       : i.formId,
            displayOrder : i.displayOrder,
            isRequired   : i.isRequired   != null ? i.isRequired   : false,
            itemType     : i.itemType,
            marks        : i.marks,
            maxRating    : i.maxRating,
            questionText : i.questionText,
            options      : (i.options || []).map(o => ({
                optionId     : o.optionId,
                formItemId   : o.formItemId,
                isCorrect    : o.isCorrect != null ? o.isCorrect : false,
                optionText   : o.optionText,
                displayOrder : o.displayOrder,
            }))
        }));
    }
    _toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    get hasItems()        { return this.items.length > 0; }
    get saveLabel()       { return this.isSaving ? 'Saving…' : 'Save All'; }
    get hasDirtyChanges() {
        return this._deletedItemIds.length > 0 ||
               this._deletedOptionIds.length > 0 ||
               this.items.some(i => i._dirty);
    }
    get formTypeBadge(){ return this.formHeader?.Type__c || ''; }
    get formStatus()   { return this.formHeader?.Status__c || ''; }
    get formName()     { return this.formHeader?.Name__c || ''; }
    get statusVariant(){
        const map = { Active: 'success', Inactive: 'error', Draft: 'warning' };
        return map[this.formStatus] || 'inverse';
    }

    get itemsWithMeta() {
        return this.items.map((item, idx) => ({
            ...item,
            isFirst : idx === 0,
            isLast  : idx === this.items.length - 1,
            hasOptions : HAS_OPTIONS.has(item.itemType),
            hasRating  : HAS_RATING.has(item.itemType),
            hasMarks   : this.formHeader?.Is_Scored__c,
        }));
    }
}