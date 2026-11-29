package vn.edu.vhu.ltdd.gymadmin;

import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;

import androidx.appcompat.app.AppCompatActivity;

public class MainActivity extends AppCompatActivity {

    private Button btnManageMembers, btnManagePackages, btnManageClasses;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        btnManageMembers = findViewById(R.id.btnManageMembers);
        btnManagePackages = findViewById(R.id.btnManagePackages);
        btnManageClasses = findViewById(R.id.btnManageClasses);

        // 1. Chuyển sang màn hình quản lý Hội viên
        btnManageMembers.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Intent intent = new Intent(MainActivity.this, MemberListActivity.class);
                startActivity(intent);
            }
        });

        // 2. Chuyển sang màn hình quản lý Gói tập
        btnManagePackages.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Intent intent = new Intent(MainActivity.this, GoiTapActivity.class);
                startActivity(intent);
            }
        });

        // 3. Chuyển sang màn hình quản lý Lớp học
        btnManageClasses.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Intent intent = new Intent(MainActivity.this, ClassListActivity.class);
                startActivity(intent);
            }
        });
    }
}
