/* 07-07-2025 
add batch process: 
save contact_Mask and LD_Mask for each images, 
save contact results in excel, 
close all
*/ 





dir = getDirectory("Choose a folder with *_LD.tif and *_mito.tif images");
//if (dir ==null) exit("No folder selected.");


list = getFileList(dir);
setBatchMode(true);


// Prepare results array
resultsHeader = "Filename,Volume_Org1,Volume_Contact,Contact_Ratio\n";
resultsText = resultsHeader;

for (i = 0; i < list.length; i++) {
    file = list[i];
    if (endsWith(file, "_LD.tif")) {
        baseName = replace(file, "_LD.tif", "");
        mitoFile = baseName + "_mito.tif";

        if (File.exists(dir + mitoFile)) {
            print("Processing: " + baseName);

            // Open image pair
            open(dir + file);
            open(dir + mitoFile);

            // Run your full macro (must not start with `if (nImages > 1)`; assume images are opened)
            
            runMacro("E:\\OneDrive - UC San Diego\\UCI Lab\\1- Lab data\\AW272 031425\\AW299 SIM2 updated\\ContactJ4All_v5_All.ijm");
            
            
            tempFile = dir + "Temp_ContactJ.xlsx";
            if (File.exists(tempFile)) {
                text = File.openAsString(tempFile);
                lines = split(text, "\n");
                for (j = 0; j < lines.length; j++) {
                	if (startsWith(lines[j], "Filename") && i > 0) continue; // skip header after first
                	if (lines[j] != "") resultsText += lines[j] + "\n";}
            } else {
                print("⚠️ Temp_ContactJ.csv not found for " + baseName);
                resultsText += baseName + ",ERROR,ERROR,ERROR\n";
            }
            



            // Save mask images
            selectWindow("Org1_Mask_Full");
            saveAs("Tiff", dir + baseName + "_Org1_Mask_Full.tif");
            selectWindow("ContactJ_Result");
            saveAs("Tiff", dir + baseName + "_ContactJ_Result.tif");

            // Close all
            run("Close All");
        }
    }
}





