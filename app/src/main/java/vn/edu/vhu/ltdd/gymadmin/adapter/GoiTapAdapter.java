package vn.edu.vhu.ltdd.gymadmin.adapter;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;
import vn.edu.vhu.ltdd.gymadmin.R;
import vn.edu.vhu.ltdd.gymadmin.model.GoiTap;
import java.util.List;

public class GoiTapAdapter extends RecyclerView.Adapter<GoiTapAdapter.GoiTapViewHolder> {

    private Context context;
    private List<GoiTap> goiTapList;
    private OnItemClickListener listener;

    public interface OnItemClickListener {
        void onEditClick(GoiTap goiTap);
        void onDeleteClick(GoiTap goiTap);
    }

    public GoiTapAdapter(Context context, List<GoiTap> goiTapList, OnItemClickListener listener) {
        this.context = context;
        this.goiTapList = goiTapList;
        this.listener = listener;
    }

    @NonNull
    @Override
    public GoiTapViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(context).inflate(R.layout.item_goi_tap, parent, false);
        return new GoiTapViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull GoiTapViewHolder holder, int position) {
        GoiTap goiTap = goiTapList.get(position);
        holder.tvTenGoiTap.setText(goiTap.getTenGoiTap());
        holder.tvThoiHan.setText("Thời hạn: " + goiTap.getThoiHan() + " ngày");
        holder.tvGiaGoiTap.setText(String.format("%,.0f đ", goiTap.getGiaGoiTap()));

        // Xử lý sự kiện click vào item nếu cần chỉnh sửa/xóa sau này
        holder.itemView.setOnClickListener(v -> {
            if (listener != null) {
                listener.onEditClick(goiTap);
            }
        });
    }

    @Override
    public int getItemCount() {
        return goiTapList != null ? goiTapList.size() : 0;
    }

    public static class GoiTapViewHolder extends RecyclerView.ViewHolder {
        TextView tvTenGoiTap, tvThoiHan, tvGiaGoiTap;

        public GoiTapViewHolder(@NonNull View itemView) {
            super(itemView);
            tvTenGoiTap = itemView.findViewById(R.id.tvTenGoiTap);
            tvThoiHan = itemView.findViewById(R.id.tvThoiHan);
            tvGiaGoiTap = itemView.findViewById(R.id.tvGiaGoiTap);
        }
    }
}
