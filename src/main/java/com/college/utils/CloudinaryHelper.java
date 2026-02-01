package com.college.utils;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.util.Map;

public class CloudinaryHelper {

    // Tumhare credentials (maine wahi rakhe hain jo tune bheje the)
    private static final String CLOUD_NAME = "dussdbkiv"; 
    private static final String API_KEY = "582513789152314";
    private static final String API_SECRET = "cmjDB85Byt2PEZHUM2YJF1uPgJk";

    public static String uploadFile(Part part) {
        try {
            // 1. Cloudinary Setup
            Cloudinary cloudinary = new Cloudinary(ObjectUtils.asMap(
                "cloud_name", CLOUD_NAME,
                "api_key", API_KEY,
                "api_secret", API_SECRET
            ));

            // 2. Direct RAM se data padho (Disk par save karne ki zarurat nahi)
            // Ye line file ko bytes mein convert karti hai bina C: drive touch kiye
            byte[] imageBytes = part.getInputStream().readAllBytes();

            // 3. Seedha Bytes Upload karo
            // Cloudinary bina file banaye bhi bytes upload kar sakta hai
            Map uploadResult = cloudinary.uploader().upload(imageBytes, ObjectUtils.emptyMap());

            // 4. Image ka URL return karo
            return (String) uploadResult.get("secure_url");

        } catch (Exception e) {
            e.printStackTrace();
            return null; // Agar fail hua toh null bhejega
        }
    }
}