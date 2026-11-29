package vn.edu.vhu.ltdd.gymadmin;

import android.os.Bundle;
import android.widget.Button;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import vn.edu.vhu.ltdd.gymadmin.adapter.GoiTapAdapter;
import vn.edu.vhu.ltdd.gymadmin.api.ApiClient;
import vn.edu.vhu.ltdd.gymadmin.api.ApiService;
import vn.edu.vhu.ltdd.gymadmin.model.GoiTap;
import vn.edu.vhu.ltdd.gymadmin.utils.TokenStore;
import java.util.ArrayList;
import java.util.List;
import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class GoiTapActivity extends AppCompatActivity {

    private RecyclerView recyclerView;
    private GoiTapAdapter adapter;
    private List<GoiTap> goiTapList;
    private Button btnThemGoiTap;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_goi_tap);

        recyclerView = findViewById(R.id.recyclerViewGoiTap);
        btnThemGoiTap = findViewById(R.id.btnThemGoiTap);

        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        goiTapList = new ArrayList<>();
        
        adapter = new GoiTapAdapter(this, goiTapList, new GoiTapAdapter.OnItemClickListener() {
            @Override
            public void onEditClick(GoiTap goiTap) {
                Toast.makeText(GoiTapActivity.this, "Sửa: " + goiTap.getTenGoiTap(), Toast.LENGTH_SHORT).show();
            }

            @Override
            public void onDeleteClick(GoiTap goiTap) {
                Toast.makeText(GoiTapActivity.this, "Xóa: " + goiTap.getTenGoiTap(), Toast.LENGTH_SHORT).show();
            }
        });
        
        recyclerView.setAdapter(adapter);

        // Hiển thị dữ liệu mẫu ngay lập tức
        loadFallbackGoiTap();

        // Gọi API lấy dữ liệu gói tập
        layDanhSachGoiTap();
    }

    private void layDanhSachGoiTap() {
        String token = "Bearer " + TokenStore.getToken(this);
        ApiService apiService = ApiClient.getService(this);

        apiService.layDanhSachGoiTap(token).enqueue(new Callback<List<GoiTap>>() {
            @Override
            public void onResponse(Call<List<GoiTap>> call, Response<List<GoiTap>> response) {
                if (response.isSuccessful() && response.body() != null && !response.body().isEmpty()) {
                    goiTapList.clear();
                    goiTapList.addAll(response.body());
                    adapter.notifyDataSetChanged();
                }
            }

            @Override
            public void onFailure(Call<List<GoiTap>> call, Throwable t) {
                // Giữ nguyên dữ liệu mẫu
            }
        });
    }

    private void loadFallbackGoiTap() {
        goiTapList.clear();
        goiTapList.add(new GoiTap("1", "Gói Yoga Cơ Bản (Mẫu)", 300000, 30));
        goiTapList.add(new GoiTap("2", "Gói Gym VIP (Mẫu)", 600000, 30));
        goiTapList.add(new GoiTap("3", "Gói Yoga Nâng Cao (Mẫu)", 1000000, 90));
        adapter.notifyDataSetChanged();
    }
}
