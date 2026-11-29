package vn.edu.vhu.ltdd.gymadmin;

import android.os.Bundle;

import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import vn.edu.vhu.ltdd.gymadmin.adapter.ClassAdapter;
import vn.edu.vhu.ltdd.gymadmin.api.ApiClient;
import vn.edu.vhu.ltdd.gymadmin.api.ApiService;
import vn.edu.vhu.ltdd.gymadmin.model.GymClass;

import java.util.ArrayList;
import java.util.List;

import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class ClassListActivity extends AppCompatActivity {

    private RecyclerView recyclerView;
    private ClassAdapter classAdapter;
    private ApiService apiService;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_member_list);

        recyclerView = findViewById(R.id.recyclerViewMembers);
        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        
        classAdapter = new ClassAdapter(new ArrayList<>());
        recyclerView.setAdapter(classAdapter);

        // Hiển thị dữ liệu mẫu ngay lập tức
        loadFallbackClasses();

        apiService = ApiClient.getService(this);
        fetchClasses();
    }

    private void fetchClasses() {
        apiService.getClasses().enqueue(new Callback<List<GymClass>>() {
            @Override
            public void onResponse(Call<List<GymClass>> call, Response<List<GymClass>> response) {
                if (response.isSuccessful() && response.body() != null && !response.body().isEmpty()) {
                    List<GymClass> classes = response.body();
                    classAdapter.updateData(classes);
                }
            }

            @Override
            public void onFailure(Call<List<GymClass>> call, Throwable t) {
                // Giữ nguyên dữ liệu mẫu
            }
        });
    }

    private void loadFallbackClasses() {
        List<GymClass> fallback = new ArrayList<>();
        fallback.add(new GymClass("Yoga Cơ Bản (Mẫu)", "Cô Mai", "Thứ 2-4-6, 18:00"));
        fallback.add(new GymClass("Gym Nâng Cao (Mẫu)", "Thầy Hùng", "Thứ 3-5-7, 19:30"));
        classAdapter.updateData(fallback);
    }
}
