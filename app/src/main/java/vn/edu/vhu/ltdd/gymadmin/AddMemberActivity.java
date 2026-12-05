package vn.edu.vhu.ltdd.gymadmin;

import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import vn.edu.vhu.ltdd.gymadmin.api.ApiClient;
import vn.edu.vhu.ltdd.gymadmin.api.ApiService;
import vn.edu.vhu.ltdd.gymadmin.model.Member;

import retrofit2.Call;
import retrofit2.Callback;
import retrofit2.Response;

public class AddMemberActivity extends AppCompatActivity {

    private EditText edtName, edtPhone, edtEmail;
    private Button btnSave;
    private ApiService apiService;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_add_member);

        edtName = findViewById(R.id.edtName);
        edtPhone = findViewById(R.id.edtPhone);
        edtEmail = findViewById(R.id.edtEmail);
        btnSave = findViewById(R.id.btnSave);

        apiService = ApiClient.getService(this);

        btnSave.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                String name = edtName.getText().toString().trim();
                String phone = edtPhone.getText().toString().trim();
                String email = edtEmail.getText().toString().trim();

                if (name.isEmpty() || phone.isEmpty()) {
                    Toast.makeText(AddMemberActivity.this, "Vui lòng nhập tên và số điện thoại", Toast.LENGTH_SHORT).show();
                    return;
                }

                sendNewMemberToServer(name, phone, email);
            }
        });
    }

    private void sendNewMemberToServer(String name, String phone, String email) {
        Member newMember = new Member(name, phone, email);

        apiService.addMember(newMember).enqueue(new Callback<Member>() {
            @Override
            public void onResponse(Call<Member> call, Response<Member> response) {
                if (response.isSuccessful()) {
                    Toast.makeText(AddMemberActivity.this, "Thêm hội viên thành công!", Toast.LENGTH_SHORT).show();
                    finish(); // Đóng màn hình này và quay lại danh sách
                } else {
                    Toast.makeText(AddMemberActivity.this, "Lỗi từ server khi thêm hội viên", Toast.LENGTH_SHORT).show();
                }
            }

            @Override
            public void onFailure(Call<Member> call, Throwable t) {
                Toast.makeText(AddMemberActivity.this, "Lỗi kết nối: " + t.getMessage(), Toast.LENGTH_LONG).show();
            }
        });
    }
}
