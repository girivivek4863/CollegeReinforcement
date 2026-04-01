package com.college.model;

public class Timetable {
    private int id;
    private String dayOfWeek;
    private String startTime;
    private String subjectName;
    private String location;

    public Timetable() {}

    public Timetable(int id, String dayOfWeek, String startTime, String subjectName, String location) {
        this.id = id;
        this.dayOfWeek = dayOfWeek;
        this.startTime = startTime;
        this.subjectName = subjectName;
        this.location = location;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getDayOfWeek() { return dayOfWeek; }
    public void setDayOfWeek(String dayOfWeek) { this.dayOfWeek = dayOfWeek; }

    public String getStartTime() { return startTime; }
    public void setStartTime(String startTime) { this.startTime = startTime; }

    public String getSubjectName() { return subjectName; }
    public void setSubjectName(String subjectName) { this.subjectName = subjectName; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
}