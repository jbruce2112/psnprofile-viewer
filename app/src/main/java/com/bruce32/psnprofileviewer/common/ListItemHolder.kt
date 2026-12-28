package com.bruce32.psnprofileviewer.common

import android.graphics.Color
import androidx.core.content.ContextCompat
import androidx.recyclerview.widget.RecyclerView
import com.bruce32.psnprofileviewer.R
import com.bruce32.psnprofileviewer.databinding.ListItemTemplateBinding

class ListItemHolder(
    private val binding: ListItemTemplateBinding,
    private val imageLoader: ImageLoader = GlideImageLoader()
) : RecyclerView.ViewHolder(binding.root) {

    fun bind(viewModel: ListItemViewModel, onClick: ((itemId: String) -> Unit)? = null) {
        binding.titleView.text = viewModel.title
        binding.secondaryView.text = viewModel.secondary
        binding.descriptionView.text = viewModel.description
        binding.trailingView.text = viewModel.trailingText

        binding.root.setBackgroundColor(backgroundColor(viewModel.highlighted))

        imageLoader.load(
            url = viewModel.leadingIconURL,
            view = binding.imageView
        )

        viewModel.id?.let { viewModelId ->
            binding.root.setOnClickListener {
                onClick?.invoke(viewModelId)
            }
        }
    }

    private fun backgroundColor(highlighted: Boolean): Int {
        return if (highlighted) {
            ContextCompat.getColor(binding.root.context, R.color.list_item_highlight)
        } else {
            Color.TRANSPARENT
        }
    }
}
