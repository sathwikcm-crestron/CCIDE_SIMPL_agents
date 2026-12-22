/**
 * Gets element from xpath
 * @param {String} path The xPath to find within the document
 * @param {Object} doc The document to find the node within
 * @returns {Object} the node value returned by the document
 */
function getElementByXpath(path, doc = document) {
    try {
        const normalizedPath = String(path).replace("xpath=", '');
        return doc.evaluate(normalizedPath, doc, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
    } catch (error) {
        console.error(`PRODUCT_ISSUE_DRAGDROP: Invalid XPath '${path}'.`, error);
        return null;
    }
}

/**
 * @param {Object} dataTransfer Used to hold the data that is being dragged during a drag and drop operation
 */
var dataTransfer = {
    dropEffect: '',
    effectAllowed: 'all',
    files: [],
    items: [],
    types: [],
    setData: function(format, data) {
        this.items.push({ format: format, data: data });
        this.types.push(format);
        console.log(`Data set for format ${format}: ${data}`);
    },
    getData: function(format) {
        console.log(`Data requested for format ${format}`);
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

/**
 * Performs emitting an event to simulate mouse action
 * @param {String} event The mouse event action to simulate
 * @param {String} target The xpath of the target component
 * @param {Integer} left The additional left offset position of target
 * @param {Integer} top The additional top offset position of target
 */
var emit = function(event, target) {
    if (!target) {
        console.error(`PRODUCT_ISSUE_DRAGDROP: Cannot emit '${event}' because target element is null.`);
        return false;
    }
    var evt = new Event(event, { "bubbles": true, "cancelable": false });
    evt.dataTransfer = dataTransfer;
    target.dispatchEvent(evt);
    console.log(`Event ${event} emitted on target ${target}`);
    return true;
};

/**
 * Performs a drag and drop into an iFrame of a source element
 * @param {String} src The xpath of the source component to drag
 * @param {String} tgt The xpath of the target component to drop onto
 * @param {Integer} left The additional left position to drop onto target to
 * @param {Integer} top The additional top position to drop onto target to
 * @param {String} srcInFrame True or False, indicating if source element is also within iFrame
 * @returns {Boolean} True or False, indicating success of the drag and drop action
 */
var DragNDrop = function(src, tgt) {
    const srcPath = src;
    const tgtPath = tgt;
    src = getElementByXpath(srcPath);
    tgt = getElementByXpath(tgtPath);

    if (!src) {
        console.error(`PRODUCT_ISSUE_DRAGDROP: Source element not found for XPath: ${srcPath}`);
        return false;
    }
    if (!tgt) {
        console.error(`PRODUCT_ISSUE_DRAGDROP: Target element not found for XPath: ${tgtPath}`);
        return false;
    }

    dataTransfer.clearData();

    // Set JSON data before starting the drag
    dataTransfer.setData('application/json', JSON.stringify({ key: 'value' }));

    if (!emit('dragstart', src)) {
        return false;
    }
    if (!emit('dragenter', tgt)) {
        return false;
    }
    if (!emit('dragover', tgt)) {
        return false;
    }

    var jsonData = dataTransfer.getData('application/json');
    if (jsonData) {
        try {
            const data = JSON.parse(jsonData);
            console.log('Parsed JSON data:', data);
        } catch (error) {
            console.error('PRODUCT_ISSUE_DRAGDROP: Failed to parse drag payload JSON.', error);
            return false;
        }
    } else {
        console.error('PRODUCT_ISSUE_DRAGDROP: No JSON data found in dataTransfer payload.');
        return false;
    }

    if (!emit('drop', tgt)) {
        return false;
    }
    if (!emit('dragend', src)) {
        return false;
    }

    return true;
};

function _extractRgbTriplet(colorValue) {
    if (!colorValue) {
        return null;
    }
    const matches = String(colorValue).match(/\d+/g);
    if (!matches || matches.length < 3) {
        return null;
    }
    return [Number(matches[0]), Number(matches[1]), Number(matches[2])];
}

function _isGreenRgb(rgbTriplet) {
    if (!rgbTriplet || rgbTriplet.length < 3) {
        return false;
    }
    const [r, g, b] = rgbTriplet;
    return g > r && g > b && g >= 120;
}

function _captureTargetColors(targetElement) {
    const computed = window.getComputedStyle(targetElement);
    const borderBottom = computed.borderBottomColor || '';
    const border = computed.borderColor || '';
    const background = computed.backgroundColor || '';
    const textColor = computed.color || '';

    const isGreen = _isGreenRgb(_extractRgbTriplet(borderBottom))
        || _isGreenRgb(_extractRgbTriplet(border))
        || _isGreenRgb(_extractRgbTriplet(background));

    return {
        borderBottom,
        border,
        background,
        textColor,
        isGreen
    };
}

var DragNDropWithTargetHighlight = function(src, tgt) {
    const srcPath = src;
    const tgtPath = tgt;
    src = getElementByXpath(srcPath);
    tgt = getElementByXpath(tgtPath);

    const result = {
        success: false,
        targetBorderBottomColorDuringDrag: "",
        targetBorderColorDuringDrag: "",
        targetBackgroundColorDuringDrag: "",
        targetColorDuringDrag: "",
        isGreenDuringDrag: false,
        error: ""
    };

    if (!src) {
        result.error = `PRODUCT_ISSUE_DRAGDROP: Source element not found for XPath: ${srcPath}`;
        console.error(result.error);
        return JSON.stringify(result);
    }
    if (!tgt) {
        result.error = `PRODUCT_ISSUE_DRAGDROP: Target element not found for XPath: ${tgtPath}`;
        console.error(result.error);
        return JSON.stringify(result);
    }

    dataTransfer.clearData();
    dataTransfer.setData('application/json', JSON.stringify({ key: 'value' }));

    if (!emit('dragstart', src) || !emit('dragenter', tgt)) {
        result.error = 'PRODUCT_ISSUE_DRAGDROP: Failed to emit drag events before drop.';
        return JSON.stringify(result);
    }

    const snapshots = [];

    // The green highlight can be transient; sample around dragover before drop.
    for (let i = 0; i < 3; i++) {
        if (!emit('dragover', tgt)) {
            result.error = 'PRODUCT_ISSUE_DRAGDROP: Failed to emit dragover event before drop.';
            return JSON.stringify(result);
        }
        snapshots.push(_captureTargetColors(tgt));
    }

    const greenSnapshot = snapshots.find(s => s.isGreen) || snapshots[snapshots.length - 1];
    if (greenSnapshot) {
        result.targetBorderBottomColorDuringDrag = greenSnapshot.borderBottom;
        result.targetBorderColorDuringDrag = greenSnapshot.border;
        result.targetBackgroundColorDuringDrag = greenSnapshot.background;
        result.targetColorDuringDrag = greenSnapshot.textColor;
        result.isGreenDuringDrag = !!greenSnapshot.isGreen;
    }

    var jsonData = dataTransfer.getData('application/json');
    if (!jsonData) {
        result.error = 'PRODUCT_ISSUE_DRAGDROP: No JSON data found in dataTransfer payload.';
        return JSON.stringify(result);
    }

    try {
        JSON.parse(jsonData);
    } catch (error) {
        result.error = 'PRODUCT_ISSUE_DRAGDROP: Failed to parse drag payload JSON.';
        return JSON.stringify(result);
    }

    if (!emit('drop', tgt) || !emit('dragend', src)) {
        result.error = 'PRODUCT_ISSUE_DRAGDROP: Failed to emit drop/end events.';
        return JSON.stringify(result);
    }

    result.success = true;
    return JSON.stringify(result);
};

