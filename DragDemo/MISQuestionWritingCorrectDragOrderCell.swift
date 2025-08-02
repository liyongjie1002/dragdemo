//
//  MISQuestionWritingCorrectDragOrderCell.swift
//  DragDemo
//
//  Created by liyongjie03 on 2025/7/23.
//

import UIKit

class MISQuestionDragOrderImageModel: NSObject {
    var image = UIImage() // 拍照或相册选择的UIImage，可能会重复
    var imageId = ""      // 唯一的，用于删除操作，可使用image数量标识
    var isEditing = false
}

class MISQuestionWritingCorrectDragOrderCell: UICollectionViewCell {
    
    var imageModel = MISQuestionDragOrderImageModel() {
        didSet {
            self.operateImageView.image = imageModel.image
            self.titleLabel.text = imageModel.imageId
        }
    }
    
    var onDeleteClickBlock: ((_ imageId: String) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc func didClickDelete() {
        if self.imageModel.isEditing {
            // 正在编辑不可点击
            print("删除了吗11111")
            return
        }
        print("删除了吗2222")
        self.onDeleteClickBlock?(self.imageModel.imageId)
    }
    
    private func setupUI() {
        self.contentView.addSubview(self.operateImageView)
        self.contentView.addSubview(self.titleLabel)
        self.contentView.addSubview(self.deleteButton)
        
        self.operateImageView.mas_makeConstraints { make in
            make?.edges.mas_equalTo()(0)
        }
        self.titleLabel.mas_makeConstraints { make in
            make?.center.mas_equalTo()(0)
        }
        self.deleteButton.mas_makeConstraints { make in
            make?.top.right().mas_equalTo()(0)
            make?.width.height().mas_equalTo()(18)
        }
    }
    
    private lazy var operateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.borderWidth = 1
        imageView.layer.borderColor = UIColor.white.withAlphaComponent(0.4).cgColor
        imageView.layer.cornerRadius = 6
        imageView.layer.masksToBounds = true
        return imageView
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .red
        return label
    }()
    
    private lazy var deleteButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "icon_item_delete"), for: .normal)
        button.addTarget(self, action: #selector(didClickDelete), for: .touchUpInside)
        return button
    }()
    
}
