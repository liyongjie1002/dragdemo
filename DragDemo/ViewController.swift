//
//  ViewController.swift
//  DragDemo
//
//  Created by liyongjie03 on 2025/7/23.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet var bottomView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupUI()
    }
    
    func setupUI() {
        self.view.addSubview(self.dragView)
        self.dragView.mas_makeConstraints { make in
            make?.left.right().mas_equalTo()(0)
            make?.bottom.mas_equalTo()(self.bottomView.mas_top)
            make?.height.mas_equalTo()(120)
        }
    }

    @IBAction func didClickCamera() {
        if self.dragView.imageCount >= 18 {
            return
        }
        let image = UIImage(named: "icon_item") ?? UIImage()
        self.dragView.addImage(image)
    }
    
    lazy var dragView: MISQuestionWritingCorrectDragView = {
        let view = MISQuestionWritingCorrectDragView()
        view.onCorrectClickBlock = { images in
            print("去批改\(images.count)")
        }
        return view
    }()
    
}

