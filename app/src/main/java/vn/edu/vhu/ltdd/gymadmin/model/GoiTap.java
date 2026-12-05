package vn.edu.vhu.ltdd.gymadmin.model;

import com.google.gson.annotations.SerializedName;

public class GoiTap {
    @SerializedName("_id") // Khớp với trường id trong MongoDB/Node.js nếu có
    private String id;

    @SerializedName("tenGoiTap")
    private String tenGoiTap;

    @SerializedName("giaGoiTap")
    private double giaGoiTap;

    @SerializedName("thoiHan")
    private int thoiHan; // Số ngày hoặc số tháng

    // Constructor rỗng
    public GoiTap() {}

    // Constructor đầy đủ
    public GoiTap(String id, String tenGoiTap, double giaGoiTap, int thoiHan) {
        this.id = id;
        this.tenGoiTap = tenGoiTap;
        this.giaGoiTap = giaGoiTap;
        this.thoiHan = thoiHan;
    }

    // Các hàm Getter và Setter
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getTenGoiTap() { return tenGoiTap; }
    public void setTenGoiTap(String tenGoiTap) { this.tenGoiTap = tenGoiTap; }

    public double getGiaGoiTap() { return giaGoiTap; }
    public void setGiaGoiTap(double giaGoiTap) { this.giaGoiTap = giaGoiTap; }

    public int getThoiHan() { return thoiHan; }
    public void setThoiHan(int thoiHan) { this.thoiHan = thoiHan; }
}
