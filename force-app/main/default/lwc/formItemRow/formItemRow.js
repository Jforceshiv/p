import { LightningElement, api, track } from 'lwc';

const ITEM_TYPE_OPTIONS = [
    { label: 'Radio',    value: 'Radio' },
    { label: 'Checkbox', value: 'Checkbox' },
    { label: 'Text',     value: 'Text' },
    { label: 'Rating',   value: 'Rating' },
];

const RATING_OPTIONS = [3,4,5,6,7,8,9,10].map(n => ({ label: String(n), value: String(n) }));

export default class FormItemRow extends LightningElement {
    @api item;   // full item object from parent (including _key, options, hasOptions, hasRating, hasMarks)

    get itemTypeOptions() { return ITEM_TYPE_OPTIONS; }
    get ratingOptions()   { return RATING_OPTIONS; }

    // ─── Computed Getters ─────────────────────────────────────────────────────
    get cardClass() {
        let cls = 'fir-card slds-card slds-card_boundary';
        if (this.item._dragging) cls += ' fir-card--dragging';
        else if (this.item._dirty) cls += ' fir-card--dirty';
        if (this.item._dragOver) cls += ' fir-card--dragover';
        return cls;
    }

    get expandIcon() {
        return this.item._expanded ? 'utility:chevrondown' : 'utility:chevronright';
    }

    get itemTypeLabel() {
        const match = ITEM_TYPE_OPTIONS.find(o => o.value === this.item.itemType);
        return match ? match.label : '';
    }

    get typeIconName() {
        const map = {
            Radio    : 'utility:radio_button',
            Checkbox : 'utility:checklist',
            Text     : 'utility:text',
            Rating   : 'utility:rating',
        };
        return map[this.item.itemType] || 'utility:question';
    }

    get maxRatingValue() {
        return this.item.maxRating ? String(this.item.maxRating) : '5';
    }

    get marksValue() {
        return this.item.marks != null ? this.item.marks : '';
    }

    get isRequired() {
        return this.item.isRequired === true;
    }

    get questionPlaceholder() {
        const map = {
            Radio    : 'e.g. Which option best describes…',
            Checkbox : 'e.g. Select all that apply…',
            Text     : 'e.g. Please describe your experience…',
            Rating   : 'e.g. Rate the overall quality…',
        };
        return map[this.item.itemType] || 'Enter question text…';
    }

    get ratingStars() {
        const max = parseInt(this.maxRatingValue, 10) || 5;
        return Array.from({ length: max }, (_, i) => ({ key: i, filled: true }));
    }

    get hasOptions()  { return this.item.hasOptions; }
    get hasRating()   { return this.item.hasRating;  }
    get hasMarks()    { return this.item.hasMarks;   }

    get isFirst()  { return this.item.isFirst;  }
    get isLast()   { return this.item.isLast;   }
    get expanded() { return this.item._expanded; }

    // ─── Drag handle events ───────────────────────────────────────────────────
    handleDragHandleMouseDown(e) {
        // Make the whole card draggable only when dragging from the handle
        const card = this.template.querySelector('.fir-card');
        if (card) card.setAttribute('draggable', 'true');
    }

    handleDragHandleMouseUp() {
        const card = this.template.querySelector('.fir-card');
        if (card) card.setAttribute('draggable', 'false');
    }

    handleNativeDragStart(e) {
        e.stopPropagation();
        e.dataTransfer.effectAllowed = 'move';
        e.dataTransfer.setData('text/plain', this.item._key);
        this._dispatch('dragstart', { key: this.item._key });
    }

    handleNativeDragEnter(e) {
        e.preventDefault();
        e.stopPropagation();
        this._dispatch('dragenter', { key: this.item._key });
    }

    handleNativeDragOver(e) {
        e.preventDefault();
        e.dataTransfer.dropEffect = 'move';
    }

    handleNativeDragEnd(e) {
        e.stopPropagation();
        const card = this.template.querySelector('.fir-card');
        if (card) card.setAttribute('draggable', 'false');
        this._dispatch('dragend', {});
    }

    handleNativeDrop(e) {
        e.preventDefault();
        e.stopPropagation();
    }

    // ─── Item-level events ────────────────────────────────────────────────────
    handleToggleExpand() {
        this._dispatch('toggleexpand', { key: this.item._key });
    }

    handleMoveUp(e) {
        e.stopPropagation();
        this._dispatch('moveup', { key: this.item._key });
    }

    handleMoveDown(e) {
        e.stopPropagation();
        this._dispatch('movedown', { key: this.item._key });
    }

    handleDeleteItem(e) {
        e.stopPropagation();
        this._dispatch('deleteitem', { key: this.item._key, itemId: this.item.itemId });
    }

    handleQuestionTextChange(e) {
        this._dispatchChange('questionText', e.target.value);
    }

    handleItemTypeChange(e) {
        this._dispatchChange('itemType', e.detail.value);
    }

    handleIsRequiredChange(e) {
        this._dispatchChange('isRequired', e.target.checked);
    }

    handleMarksChange(e) {
        this._dispatchChange('marks', e.target.value ? parseInt(e.target.value, 10) : null);
    }

    handleMaxRatingChange(e) {
        this._dispatchChange('maxRating', e.detail.value ? parseInt(e.detail.value, 10) : null);
    }

    // ─── Option-level events ──────────────────────────────────────────────────
    handleOptionTextChange(e) {
        const optKey = e.currentTarget.dataset.optkey;
        this._dispatchOptionChange(optKey, 'optionText', e.target.value);
    }

    handleIsCorrectChange(e) {
        const optKey = e.currentTarget.dataset.optkey;
        this._dispatchOptionChange(optKey, 'isCorrect', e.target.checked);
    }

    handleAddOption() {
        this._dispatch('addoption', { itemKey: this.item._key });
    }

    handleDeleteOption(e) {
        const optKey   = e.currentTarget.dataset.optkey;
        const optionId = e.currentTarget.dataset.optionid;
        this._dispatch('deleteoption', { itemKey: this.item._key, optKey, optionId });
    }

    handleMoveOptionUp(e) {
        const optKey = e.currentTarget.dataset.optkey;
        this._dispatch('moveoptionup', { itemKey: this.item._key, optKey });
    }

    handleMoveOptionDown(e) {
        const optKey = e.currentTarget.dataset.optkey;
        this._dispatch('moveoptiondown', { itemKey: this.item._key, optKey });
    }

    get optionsWithMeta() {
        const opts = this.item.options || [];
        return opts.map((o, idx) => ({
            ...o,
            isFirst: idx === 0,
            isLast : idx === opts.length - 1,
        }));
    }

    // ─── Private helpers ──────────────────────────────────────────────────────
    _dispatch(name, detail) {
        this.dispatchEvent(new CustomEvent(name, { detail, bubbles: true, composed: true }));
    }

    _dispatchChange(field, value) {
        this._dispatch('itemchange', { key: this.item._key, field, value });
    }

    _dispatchOptionChange(optKey, field, value) {
        this._dispatch('optionchange', { itemKey: this.item._key, optKey, field, value });
    }
}