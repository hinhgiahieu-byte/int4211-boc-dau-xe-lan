package vn.edu.vhu.ltdd.gymadmin.adapter;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.recyclerview.widget.RecyclerView;

import vn.edu.vhu.ltdd.gymadmin.R;
import vn.edu.vhu.ltdd.gymadmin.model.GymClass;

import java.util.List;

public class ClassAdapter extends RecyclerView.Adapter<ClassAdapter.ClassViewHolder> {

    private List<GymClass> classList;

    public ClassAdapter(List<GymClass> classList) {
        this.classList = classList;
    }

    public void updateData(List<GymClass> newClasses) {
        this.classList = newClasses;
        notifyDataSetChanged();
    }

    @NonNull
    @Override
    public ClassViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View view = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_class, parent, false);
        return new ClassViewHolder(view);
    }

    @Override
    public void onBindViewHolder(@NonNull ClassViewHolder holder, int position) {
        GymClass gymClass = classList.get(position);
        holder.tvClassName.setText(gymClass.getClassName() != null ? gymClass.getClassName() : "Tên lớp");
        holder.tvClassDetails.setText("HLV: " + (gymClass.getTrainerName() != null ? gymClass.getTrainerName() : "Chưa có") + " | Lịch: " + (gymClass.getSchedule() != null ? gymClass.getSchedule() : "Chưa có"));
    }

    @Override
    public int getItemCount() {
        return classList != null ? classList.size() : 0;
    }

    public static class ClassViewHolder extends RecyclerView.ViewHolder {
        TextView tvClassName, tvClassDetails;

        public ClassViewHolder(@NonNull View itemView) {
            super(itemView);
            tvClassName = itemView.findViewById(R.id.tvClassName);
            tvClassDetails = itemView.findViewById(R.id.tvClassDetails);
        }
    }
}
