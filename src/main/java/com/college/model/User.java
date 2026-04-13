package com.college.model;

public class User {
    private int id;
    private String fullName;
    private String email;
    private String username;  // Naya Field
    private String mobileNo;  // Naya Field
    private String password;
    private String role;
    private String rollNumber;
    private String course;
    private int year;
    private String idCardImage;
    private String accountStatus;
    private String status;

    public User() {
        super();
    }

    // Updated Constructor
    public User(String fullName, String email, String username, String mobileNo, String password, String role, String rollNumber, String course, int year, String idCardImage) {
        super();
        this.fullName = fullName;
        this.email = email;
        this.username = username;
        this.mobileNo = mobileNo;
        this.password = password;
        this.role = role;
        this.rollNumber = rollNumber;
        this.course = course;
        this.year = year;
        this.idCardImage = idCardImage;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getUsername() { return username; } // Naya Getter
    public void setUsername(String username) { this.username = username; } // Naya Setter

    public String getMobileNo() { return mobileNo; } // Naya Getter
    public void setMobileNo(String mobileNo) { this.mobileNo = mobileNo; } // Naya Setter

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getRollNumber() { return rollNumber; }
    public void setRollNumber(String rollNumber) { this.rollNumber = rollNumber; }

    public String getCourse() { return course; }
    public void setCourse(String course) { this.course = course; }

    public int getYear() { return year; }
    public void setYear(int year) { this.year = year; }

    public String getIdCardImage() { return idCardImage; }
    public void setIdCardImage(String idCardImage) { this.idCardImage = idCardImage; }
    
    public String getAccountStatus() { return accountStatus; }
    public void setAccountStatus(String accountStatus) { this.accountStatus = accountStatus; }
    
    
 // Baki fields ke neeche add kar:
    private String profilePic;
    private String section;

    // Naye Getters aur Setters
    public String getProfilePic() { return profilePic; }
    public void setProfilePic(String profilePic) { this.profilePic = profilePic; }

    public String getSection() { return section; }
    public void setSection(String section) { this.section = section; }
    
    
    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}