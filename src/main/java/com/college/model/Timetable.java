package com.college.model;

public class Timetable {
    private int id;
    private String dayOfWeek;
    private String startTime;
    private String subjectName;
    private String location;
    private String course;
    private String year;
    private String section;
    private String endTime;
    private String professorName;

    public Timetable() {}

    public Timetable(int id, String dayOfWeek, String startTime, String endTime, String subjectName, String professorName, String location, String course, String year, String section) {
        this.id = id;
        this.dayOfWeek = dayOfWeek;
        this.startTime = startTime;
        this.endTime = endTime;
        this.subjectName = subjectName;
        this.professorName = professorName;
        this.location = location;
        this.course = course;
        this.year = year;
        this.section = section;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getDayOfWeek() { return dayOfWeek; }
    public void setDayOfWeek(String dayOfWeek) { this.dayOfWeek = dayOfWeek; }

    public String getStartTime() { return startTime; }
    public void setStartTime(String startTime) { this.startTime = startTime; }

    public String getEndTime() { return endTime; }
    public void setEndTime(String endTime) { this.endTime = endTime; }

    public String getSubjectName() { return subjectName; }
    public void setSubjectName(String subjectName) { this.subjectName = subjectName; }

    public String getProfessorName() { return professorName; }
    public void setProfessorName(String professorName) { this.professorName = professorName; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public String getCourse() { return course; }
    public void setCourse(String course) { this.course = course; }

    public String getYear() { return year; }
    public void setYear(String year) { this.year = year; }

    public String getSection() { return section; }
    public void setSection(String section) { this.section = section; }
}