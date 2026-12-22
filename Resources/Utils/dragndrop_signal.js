function DragNDrop(sourceXpath, targetXpath) {

    function getElement(xpath) {
        return document.evaluate(
            xpath,
            document,
            null,
            XPathResult.FIRST_ORDERED_NODE_TYPE,
            null
        ).singleNodeValue;
    }

    const source = getElement(sourceXpath);
    const target = getElement(targetXpath);

    if (!source || !target) {
        throw new Error("Source or Target not found");
    }

    const dataTransfer = new DataTransfer();

    const dragStart = new DragEvent('dragstart', {
        dataTransfer,
        bubbles: true
    });

    const dragOver = new DragEvent('dragover', {
        dataTransfer,
        bubbles: true
    });

    const drop = new DragEvent('drop', {
        dataTransfer,
        bubbles: true
    });

    const dragEnd = new DragEvent('dragend', {
        dataTransfer,
        bubbles: true
    });

    source.dispatchEvent(dragStart);
    target.dispatchEvent(dragOver);
    target.dispatchEvent(drop);
    source.dispatchEvent(dragEnd);

    return true;
}