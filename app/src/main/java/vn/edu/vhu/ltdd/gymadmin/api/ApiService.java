package vn.edu.vhu.ltdd.gymadmin.api;

import vn.edu.vhu.ltdd.gymadmin.model.GoiTap;
import vn.edu.vhu.ltdd.gymadmin.model.GymClass;
import vn.edu.vhu.ltdd.gymadmin.model.Member;
import java.util.List;
import retrofit2.Call;
import retrofit2.http.Body;
import retrofit2.http.GET;
import retrofit2.http.POST;
import retrofit2.http.Header;

public interface ApiService {

    // API Đăng nhập
    @POST("api/auth/login") // Sửa lại đường dẫn endpoint cho đúng với server nhóm bạn nếu cần
    Call<LoginResponse> dangNhap(@Body LoginRequest request);

    // API Lấy danh sách gói tập
    @GET("api/goitap") // Sửa lại đường dẫn endpoint lấy gói tập cho đúng với server nhóm bạn
    Call<List<GoiTap>> layDanhSachGoiTap(@Header("Authorization") String token);

    // API Lấy danh sách hội viên
    @GET("api/members")
    Call<List<Member>> getMembers();

    // API Thêm hội viên mới
    @POST("api/members")
    Call<Member> addMember(@Body Member member);

    // API Lấy danh sách lớp học
    @GET("api/classes")
    Call<List<GymClass>> getClasses();

    // --- Các lớp dữ liệu hỗ trợ cho việc Đăng nhập ---
    class LoginRequest {
        public String email;
        public String matKhau;

        public LoginRequest(String email, String matKhau) {
            this.email = email;
            this.matKhau = matKhau;
        }
    }

    class LoginResponse {
        public String token;
        public NguoiDung nguoiDung;

        public static class NguoiDung {
            public String id;
            public String hoTen;
            public String email;
            public String vaiTro; // ví dụ: "admin"
        }
    }
}
