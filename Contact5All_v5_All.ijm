
/* 04-16-2025
 * The oringnal code will run out of memory for large z-stack.
 * Addie revised colocalization function, procede image slide by slide to save memory
 */
 
/* 04-27-2025 
 *  single threholding does not work well for SIM images, 
 *  added Gaussian + rolling + lower bound to GUI
 */

// 2025-06-24 merged volume calculations
// 2025-07-03 corrected cross-parameter problem in coloc_contactj_slice_by_slice function



if (nImages > 1) {

    if (isOpen("Results")) IJ.deleteRows(0, nResults);
    run("ROI Manager...");
    roiManager("reset");
    IJ.deleteRows(0, nResults);

    run("Set Measurements...", "area mean min shape integrated display redirect=None decimal=5");
    run("Options...", "iterations=1 count=1 do=Nothing");

    // -------------------- GUI --------------------
    ratio = 50;
    thresholdList = newArray("Otsu dark", "Default dark", "Huang dark", "Intermodes dark", "IsoData dark", "Li dark", "MaxEntropy dark", "Mean dark", "MinError dark", "Minimum dark", "Moments dark", "Percentile dark", "RenyiEntropy dark", "Shanbhag dark", "Triangle dark", "Yen dark");

    Dialog.create("ContactJ4All");
    Dialog.addMessage("\n Organelle 1\n ");
    Dialog.addImageChoice("Image Organelle 1");
    Dialog.addChoice("Threshold organelle 1:", thresholdList);
    Dialog.addNumber("Minimum intensity for Organelle 1:", 8);
    Dialog.addNumber("Gaussian Blur Sigma for Organelle 1:", 5.0);
    Dialog.addNumber("Rolling Ball Radius for Organelle 1:", 50);

    Dialog.addMessage("\n Organelle 2\n ");
    Dialog.addImageChoice("Image Organelle 2");
    Dialog.addChoice("Threshold organelle 2:", thresholdList);
    Dialog.addNumber("Minimum intensity for Organelle 2:", 5);
    Dialog.addNumber("Gaussian Blur Sigma for Organelle 2:", 5.0);
    Dialog.addNumber("Rolling Ball Radius for Organelle 2:", 50);

    Dialog.addMessage("\n");
    Dialog.addNumber("Ratio colocalization (0-100):", ratio);
    Dialog.addHelp("https://github.com/UB-BioMedMicroscopy/ContactJ/tree/1.0");
    Dialog.show();

    // --- Get dialog values ---
    titleorg1 = Dialog.getImageChoice();
    threshold1 = Dialog.getChoice();
    min1 = Dialog.getNumber();
    sigma1 = Dialog.getNumber();
    rolling1 = Dialog.getNumber();

    titleorg2 = Dialog.getImageChoice();
    threshold2 = Dialog.getChoice();
    min2 = Dialog.getNumber();
    sigma2 = Dialog.getNumber();
    rolling2 = Dialog.getNumber();

    ratio = Dialog.getNumber();

    selectWindow(titleorg1); org1 = getImageID();
    selectWindow(titleorg2); org2 = getImageID();

    // -------------------- Organelle 1 --------------------
    selectImage(org1);
    run("8-bit");
    run("Gaussian Blur 3D...", "x=" + sigma1 + " y=" + sigma1 + " z=" + sigma1);
    run("Subtract Background...", "rolling=" + rolling1 + " stack");

    getDimensions(width, height, channels, slices, frames);
    meanmax = 0; slicemax = 1;
    for (i = 1; i <= slices; i++) {
        setSlice(i); run("Measure");
        mean = getResult("Mean", i-1);
        if (mean > meanmax) { slicemax = i; meanmax = mean; }
    }
    setSlice(slicemax);
    setAutoThreshold(threshold1);
    getThreshold(thresholdorg1, thresholdorg12);
    if (thresholdorg1 < min1) thresholdorg1 = min1;
    resetThreshold();

    // -------------------- Organelle 2 --------------------
    selectImage(org2);
    run("8-bit");
    run("Gaussian Blur 3D...", "x=" + sigma2 + " y=" + sigma2 + " z=" + sigma2);
    run("Subtract Background...", "rolling=" + rolling2 + " stack");

    IJ.deleteRows(0, nResults);
    meanmax = 0; slicemax = 1;
    for (i = 1; i <= slices; i++) {
        setSlice(i); run("Measure");
        mean = getResult("Mean", i-1);
        if (mean > meanmax) { slicemax = i; meanmax = mean; }
    }
    setSlice(slicemax);
    setAutoThreshold(threshold2);
    getThreshold(thresholdorg2, thresholdorg22);
    if (thresholdorg2 < min2) thresholdorg2 = min2;
    resetThreshold();

    // -------------------- Memory-safe Colocalization --------------------
    coloc_contactj_slice_by_slice(org2, org1, thresholdorg2, thresholdorg22, thresholdorg1, thresholdorg12, ratio);

    // -------------------- Skeletonize Contact Mask --------------------
    selectWindow("Colocalized_Points");
    run("Grays");
    run("8-bit");
    setOption("BlackBackground", false);
    run("Convert to Mask", "method=Default background=Dark calculate");
    run("Divide...", "value=255");
    run("Multiply...", "value=255");
    run("8-bit");
    run("Skeletonize", "stack");
    run("Skeletonize", "stack");
    rename("ContactJ_Mask");

    // -------------------- Extract ROIs --------------------
    for (i = 1; i <= nSlices; i++) {
        setSlice(i); run("Create Selection");
        if (selectionType() > -1) roiManager("Add");
    }

    roiManager("Show All"); roiManager("Show None");
    run("Grays");

    // -------------------- Merge Output Channels --------------------
    selectWindow(titleorg1); rename("c1");
    selectWindow(titleorg2); rename("c2");

    selectWindow("c1"); run("8-bit");
    selectWindow("c2"); run("8-bit");

    run("Merge Channels...", "c1=c1 c2=c2 c4=ContactJ_Mask create keep");
    rename("ContactJ_Result");
    Stack.setDimensions(3, slices, frames);

    selectWindow("c1"); rename(titleorg1);
    selectWindow("c2"); rename(titleorg2);
    roiManager("reset");

} else {
    waitForUser("ContactJ4All", "Please open two images before running the macro.");
}


// Measure volume of Organelle 1 mask stack
selectWindow("Org1_Mask_Full");
getVoxelSize(widthPix, heightPix, depthPix, unit);
voxelVolume = widthPix * heightPix * depthPix; // In microns³

getRawStatistics(nPixels, mean, min, max, std, histogram); // Collect histogram
whiteVoxels = 0;
getDimensions(width, height, channels, slices, frames);
for (i = 1; i <= slices; i++) {
    setSlice(i);
    getRawStatistics(nPixels, mean, min, max, std, histogram);
    whiteVoxels += histogram[255];
}
volume1 = whiteVoxels * voxelVolume;

print("White voxels: " + whiteVoxels);
print("Voxel volume (" + unit + "³): " + voxelVolume);
print("Total Organelle 1 Volume: " + volume1 + " " + unit + "³");


// Measure volume of ContactJ mask stack
selectWindow("ContactJ_Mask");
getRawStatistics(nPixels, mean, min, max, std, histogram);
whiteVoxels = 0;
getDimensions(width, height, channels, slices, frames);
for (i = 1; i <= slices; i++) {
    setSlice(i);
    getRawStatistics(nPixels, mean, min, max, std, histogram);
    whiteVoxels += histogram[255];
}
volume_contact = whiteVoxels * voxelVolume;

print("Total Contact Volume: " + volume_contact + " " + unit + "³");


// --- calculate ratio ---
if (volume1 > 0) {
    contactRatio = volume_contact / volume1;
    print("Contact Volume / Organelle 1 Volume: " + contactRatio);
} else {
    print("Warning: Organelle 1 volume is zero — cannot compute ratio.");
}






// ------------------------------------------------------------------------
// 🧠 Slice-by-slice memory-efficient colocalization function
// ------------------------------------------------------------------------

function coloc_contactj_slice_by_slice(green, red, lr, ur, lg, ug, A) {
    getDimensions(width, height, channels, slices, frames);
    newImage("Colocalized_Points", "8-bit black", width, height, slices);
    newImage("Org1_Mask_Full", "8-bit black", width, height, slices);

    for (i = 1; i <= slices; i++) {
        print("Processing slice " + i + "/" + slices);

        // --- Extract one slice per channel ---
        selectImage(green); setSlice(i); run("Duplicate...", "title=G");
        selectImage(red);   setSlice(i); run("Duplicate...", "title=R");

        // --- Threshold each ---
        selectWindow("G"); setThreshold(lr, 999999); run("Convert to Mask"); rename("MaskG");
        selectWindow("R"); setThreshold(lg, 999999); run("Convert to Mask"); rename("MaskR");

        // --- Save MaskR (Organelle 1) to Org1_Mask_Full ---
        selectWindow("MaskR"); run("Copy");
        selectWindow("Org1_Mask_Full"); setSlice(i); run("Paste");

        // --- Logical AND to get colocalized mask ---
        imageCalculator("AND create", "MaskG", "MaskR"); rename("ContactSlice");

        // --- Paste into result stack ---
        selectWindow("ContactSlice"); run("Copy");
        selectWindow("Colocalized_Points"); setSlice(i); run("Paste");

        // --- Cleanup ---
        close("G"); close("R");
        close("MaskG"); close("MaskR");
        close("ContactSlice");
    }
}
