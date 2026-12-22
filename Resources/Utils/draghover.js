/**
 * Simulated drag that can stop over a target without dropping (CONSIM-853 IO/Relay tests).
 *
 * Same event style as dragndrop.js (new Event + fake dataTransfer), but split into separate calls so Robot can read the
 * drop border between them: the app sets the class "can-drop" / "cant-drop" on the target row asynchronously, just after
 * dragenter/dragover, so it can not be sampled inside the same JavaScript call.
 *
 *   DragHoverStart(src, tgt)  dragstart on src, dragenter + dragover on tgt (no drop)
 *   DragHoverMoveTo(tgt)      dragleave on the current target, dragenter + dragover on a new target
 *   DragHoverDrop()           dragover + drop on the current target, dragend on src
 *   DragHoverCancel()         dragleave on the current target, dragend on src (no drop), like releasing outside / Escape
 *
 * The drag state is kept on window between the Execute Javascript calls. All functions return true/false.
 */
window.__ccideDragHover = window.__ccideDragHover || { src: null, tgt: null, dataTransfer: null };

function _dhGetElementByXpath(path) {
    try {
        const normalizedPath = String(path).replace("xpath:", '').replace("xpath=", '');
        return document.evaluate(normalizedPath, document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    } catch (error) {
        console.error(`DRAGHOVER: Invalid XPath '${path}'.`, error);
        return null;
    }
}

function _dhNewDataTransfer() {
    return {
        dropEffect: '',
        effectAllowed: 'all',
        files: [],
        items: [],
        types: [],
        setData: function(format, data) {
            this.items.push({ format: format, data: data });
            this.types.push(format);
        },
        getData: function(format) {
            const item = this.items.find(item => item.format === format);
            return item ? item.data : null;
        },
        clearData: function(format) {
            if (!format) {
                this.items = [];
                this.types = [];
                return;
            }
            this.items = this.items.filter(item => item.format !== format);
            this.types = this.types.filter(type => type !== format);
        }
    };
}

function _dhEmit(eventName, target) {
    if (!target) {
        console.error(`DRAGHOVER: Cannot emit '${eventName}' because the element is null.`);
        return false;
    }
    const evt = new Event(eventName, { "bubbles": true, "cancelable": false });
    evt.dataTransfer = window.__ccideDragHover.dataTransfer;
    target.dispatchEvent(evt);
    return true;
}

function _dhReset() {
    window.__ccideDragHover.src = null;
    window.__ccideDragHover.tgt = null;
    window.__ccideDragHover.dataTransfer = null;
}

function DragHoverStart(srcPath, tgtPath) {
    const state = window.__ccideDragHover;
    const src = _dhGetElementByXpath(srcPath);
    const tgt = _dhGetElementByXpath(tgtPath);
    if (!src) {
        console.error(`DRAGHOVER: Source element not found for XPath: ${srcPath}`);
        return false;
    }
    if (!tgt) {
        console.error(`DRAGHOVER: Target element not found for XPath: ${tgtPath}`);
        return false;
    }
    state.src = src;
    state.tgt = tgt;
    state.dataTransfer = _dhNewDataTransfer();
    state.dataTransfer.setData('application/json', JSON.stringify({ key: 'value' }));
    return _dhEmit('dragstart', src) && _dhEmit('dragenter', tgt) && _dhEmit('dragover', tgt);
}

function DragHoverMoveTo(tgtPath) {
    const state = window.__ccideDragHover;
    const tgt = _dhGetElementByXpath(tgtPath);
    if (!state.src || !tgt) {
        console.error(`DRAGHOVER: No drag in progress or target not found for XPath: ${tgtPath}`);
        return false;
    }
    if (state.tgt) {
        _dhEmit('dragleave', state.tgt);
    }
    state.tgt = tgt;
    return _dhEmit('dragenter', tgt) && _dhEmit('dragover', tgt);
}

function DragHoverDrop() {
    const state = window.__ccideDragHover;
    if (!state.src || !state.tgt) {
        console.error('DRAGHOVER: No drag in progress.');
        return false;
    }
    const ok = _dhEmit('dragover', state.tgt) && _dhEmit('drop', state.tgt) && _dhEmit('dragend', state.src);
    _dhReset();
    return ok;
}

function DragHoverCancel() {
    const state = window.__ccideDragHover;
    if (!state.src) {
        console.error('DRAGHOVER: No drag in progress.');
        return false;
    }
    if (state.tgt) {
        _dhEmit('dragleave', state.tgt);
    }
    const ok = _dhEmit('dragend', state.src);
    _dhReset();
    return ok;
}
