package com.college.model;

public class Reminder {
    private int id;
    private String title;
    private String deadline;
    private String type; // 'PERSONAL' or 'ADMIN'
    private String userEmail;
    private String course;
    private String year;
    private String section;
    private String status; // Temporary field for display (e.g. 'COMPLETED', 'PENDING')

    public Reminder() {}

    public Reminder(int id, String title, String deadline, String type, String userEmail, String course, String year, String section) {
        this.id = id;
        this.title = title;
        this.deadline = deadline;
        this.type = type;
        this.userEmail = userEmail;
        this.course = course;
        this.year = year;
        this.section = section;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDeadline() { return deadline; }
    public void setDeadline(String deadline) { this.deadline = deadline; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public String getUserEmail() { return userEmail; }
    public void setUserEmail(String userEmail) { this.userEmail = userEmail; }

    public String getCourse() { return course; }
    public void setCourse(String course) { this.course = course; }

    public String getYear() { return year; }
    public void setYear(String year) { this.year = year; }

    public String getSection() { return section; }
    public void setSection(String section) { this.section = section; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
