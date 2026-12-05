package vn.edu.vhu.ltdd.gymadmin;

import android.os.Bundle;

import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import vn.edu.vhu.ltdd.gymadmin.adapter.MemberAdapter;
import vn.edu.vhu.ltdd.gymadmin.api.ApiClient;
import vn.edu.vhu.ltdd.gymadmin.api.ApiService;
import vn.edu.vhu.ltdd.gymadmin.model.Member;

import java.util.ArrayList;
import java.util.List;

import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class MemberListActivity extends AppCompatActivity {

    private RecyclerView recyclerView;
    private MemberAdapter memberAdapter;
    private ApiService apiService;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_member_list);

        recyclerView = findViewById(R.id.recyclerViewMembers);
        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        
        memberAdapter = new MemberAdapter(new ArrayList<>());
        recyclerView.setAdapter(memberAdapter);

        // Hiển thị dữ liệu mẫu ngay lập tức để không bị màn hình trắng/trống trơn
        loadFallbackData();

        apiService = ApiClient.getService(this);
        fetchMembers();
    }

    private void fetchMembers() {
        apiService.getMembers().enqueue(new Callback<List<Member>>() {
            @Override
            public void onResponse(Call<List<Member>> call, Response<List<Member>> response) {
                if (response.isSuccessful() && response.body() != null && !response.body().isEmpty()) {
                    List<Member> members = response.body();
                    memberAdapter.updateData(members);
                }
            }

            @Override
            public void onFailure(Call<List<Member>> call, Throwable t) {
                // Giữ nguyên dữ liệu mẫu nếu gọi API lỗi
            }
        });
    }

    private void loadFallbackData() {
        List<Member> fallback = new ArrayList<>();
        fallback.add(new Member("Nguyễn Văn A (Mẫu)", "0901234567", "a@gmail.com"));
        fallback.add(new Member("Trần Thị B (Mẫu)", "0987654321", "b@gmail.com"));
        fallback.add(new Member("Lê Văn C (Mẫu)", "0911223344", "c@gmail.com"));
        memberAdapter.updateData(fallback);
    }
}
