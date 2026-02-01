package com.college.utils;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.util.Map;

public class CloudinaryHelper {

    // 🔴 YAHAN APNI DETAILS DAALNA
    private static final String CLOUD_NAME = "dussdbkiv";
    private static final String API_KEY = "582513789152314";
    private static final String API_SECRET = "cmjDB85Byt2PEZHUM2YJF1uPgJk";

    public static String uploadImage(Part filePart) {
        String imageUrl = null;
        File tempFile = null;
        
        try {
            // 1. Cloudinary Setup
            Cloudinary cloudinary = new Cloudinary(ObjectUtils.asMap(
                "cloud_name", CLOUD_NAME,
                "api_key", API_KEY,
                "api_secret", API_SECRET,
                "secure", true
            ));

            // 2. Part ko File mein convert karna padega (Safe tareeka)
            // Kyunki kabhi-kabhi direct stream upload mein issue aata hai
            tempFile = File.createTempFile("upload_", ".png");
            try (InputStream input = filePart.getInputStream()) {
                Files.copy(input, tempFile.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
            }

            // 3. Upload to Cloudinary
            Map uploadResult = cloudinary.uploader().upload(tempFile, ObjectUtils.emptyMap());

            // 4. Get URL
            imageUrl = (String) uploadResult.get("secure_url");

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            // Safai: Temp file delete kar do
            if (tempFile != null && tempFile.exists()) {
                tempFile.delete();
            }
        }
        return imageUrl;
    }
}