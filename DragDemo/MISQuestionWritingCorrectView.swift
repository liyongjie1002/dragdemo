//
//  MISQuestionDragOrderCorrectView.swift
//  DragDemo
//
//  Created by liyongjie03 on 2025/7/25.
//

// 去批改
import UIKit

class MISQuestionWritingCorrectView: UIView {
    
    private struct Constants {
        static let themeColor = UIColor(red: 78/255.0, green: 110/255.0, blue: 242/255.0, alpha: 1)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        
        self.backgroundColor = UIColor.clear
        self.addSubview(self.bgView)
        self.bgView.addSubview(self.operateImageView)
        self.bgView.addSubview(self.countLabel)
        self.addSubview(self.correctButton)
        
        self.bgView.mas_makeConstraints { make in
            make?.left.mas_equalTo()(8)
            make?.top.mas_equalTo()(0)
            make?.width.height().mas_equalTo()(54)
        }
        self.operateImageView.mas_makeConstraints { make in
            make?.top.mas_equalTo()(1)
            make?.left.mas_equalTo()(1)
            make?.bottom.mas_equalTo()(-1)
            make?.right.mas_equalTo()(-1)
        }
        self.countLabel.mas_makeConstraints { make in
            make?.top.mas_equalTo()(4)
            make?.right.mas_equalTo()(-4)
            make?.width.mas_greaterThanOrEqualTo()(18)
            make?.height.mas_equalTo()(12)
        }
        self.correctButton.mas_makeConstraints { make in
            make?.top.mas_equalTo()(self.bgView.mas_bottom)?.offset()(5)
            make?.centerX.mas_equalTo()(self.bgView)
            make?.width.mas_equalTo()(54)
            make?.height.mas_equalTo()(24)
        }
    }

    private lazy var bgView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.4)
        view.layer.cornerRadius = 6
        view.layer.masksToBounds = true
        return view
    }()
    
    lazy var operateImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    lazy var countLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.backgroundColor = Constants.themeColor
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 10, weight: .medium)
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        return label
    }()
    
    lazy var correctButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("去批改", for: .normal)
        button.setTitleColor(UIColor.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        button.setImage(UIImage(named: "icon_item_correct_arrow"), for: .normal)
        button.layer.cornerRadius = 6
        button.layer.masksToBounds = true
        button.backgroundColor = Constants.themeColor
        return button
    }()
}
