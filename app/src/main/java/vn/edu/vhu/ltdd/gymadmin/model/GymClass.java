package vn.edu.vhu.ltdd.gymadmin.model;

import com.google.gson.annotations.SerializedName;

public class GymClass {
    @SerializedName("_id")
    private String id;
    @SerializedName("className")
    private String className;
    @SerializedName("trainerName")
    private String trainerName;
    @SerializedName("schedule")
    private String schedule;

    public GymClass() {}

    public GymClass(String className, String trainerName, String schedule) {
        this.className = className;
        this.trainerName = trainerName;
        this.schedule = schedule;
    }

    public String getId() { return id; }
    public String getClassName() { return className; }
    public String getTrainerName() { return trainerName; }
    public String getSchedule() { return schedule; }
}
