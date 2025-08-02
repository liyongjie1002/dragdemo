//
//  MISQuestionWritingCorrectDragView.swift
//  DragDemo
//
//  Created by liyongjie03 on 2025/7/23.
//

// 作文批改拍照/相册排序view

import UIKit

class MISQuestionWritingCorrectDragView: UIView, UIScrollViewDelegate, UICollectionViewDelegate {
    
    var imageCount: Int {
        get {
            return self.imageModels.count
        }
    }
    
    var onCorrectClickBlock: ((_ images: [UIImage]) -> Void)?
    
    private var imageModels = [MISQuestionDragOrderImageModel]() // 图片
    
    private var draggedIndexPath: IndexPath? // 拖拽的indexPath
    private var dragingView: UIView? // 拖拽中的view
    private var dragStartPoint: CGPoint = .zero // 拖拽起始位置
    private var isScrolling = false // 触发边缘滚动
    
    private var isExpand = false
    
    var startOffsetX: CGFloat = 0
    var endOffsetX: CGFloat = 0
    
    private struct Constants {
        static let rightMargin: CGFloat = 80
        static let correntWidth: CGFloat = 80
        static let itemSpace: CGFloat = 9
        static let itemWidth: CGFloat = 54
        static let itemHeight: CGFloat = 54
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.setupUI()
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        self.collectionView.addGestureRecognizer(longPress)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func addImage(_ image: UIImage) {
        
        var imageModel = MISQuestionDragOrderImageModel()
        imageModel.image = image
        imageModel.imageId = "\(self.imageModels.count)"
        self.imageModels.append(imageModel)
        self.collectionView.reloadData()
        self.correctView.operateImageView.image = self.imageModels.last?.image ?? UIImage()
        self.correctView.countLabel.text = "\(self.imageModels.count)"
    }
    
    @objc private func didClickCorrect() {
        let images = self.imageModels.map { $0.image }
        self.onCorrectClickBlock?(images)
    }
    
    private func deleteImageModelWithImageId(_ imageId: String) {
        
        if self.imageModels.count == 1 {
            print("确定要删除吗？")
            return
        }
        self.deleteImageModel(imageId)
    }
    
    private func deleteImageModel(_ imageId: String) {
        
        var index: Int?
        for i in 0 ..< self.imageModels.count {
            let model = self.imageModels[i]
            if model.imageId == imageId {
                index = i
            }
        }
        if let targetIndex = index {
            self.imageModels.remove(at: targetIndex)
            self.collectionView.reloadData()
            
            self.correctView.operateImageView.image = self.imageModels.last?.image ?? UIImage()
            self.correctView.countLabel.text = "\(self.imageModels.count)"
        }
    }
    
    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        
        let contentView = self.collectionView // self.clipsToBounds 默认关闭
        
        let locationInCollectionView = gesture.location(in: collectionView)
        let locationInView = gesture.location(in: contentView)
        
        switch gesture.state {
        case .began:
            guard let indexPath = self.collectionView.indexPathForItem(at: locationInCollectionView),
                  let cell = self.collectionView.cellForItem(at: indexPath) else { return }
            
            self.draggedIndexPath = indexPath
            self.dragStartPoint = locationInView
            
            self.resetOffsetX()
            
            self.dragingView = cell.snapshotView(afterScreenUpdates: true)
            if let snapshotView = self.dragingView {
                let originFrame = self.collectionView.convert(cell.frame, to: contentView)
                snapshotView.frame = originFrame
                contentView.addSubview(snapshotView)
                cell.isHidden = true
            }
            
            break
        case .changed:
            guard let snapshotView = self.dragingView else { return }
    
            let contentHeight = self.collectionView.frame.size.height
            
            let translation = CGPoint(x: locationInView.x - self.dragStartPoint.x, y: locationInView.y - dragStartPoint.y)
            let moveCenter = CGPoint(x: snapshotView.center.x + translation.x, y: contentHeight/2.0)
    
            let limitWidth = max(self.collectionView.contentSize.width - Constants.itemWidth, self.collectionView.frame.size.width - Constants.itemWidth)
            let limitRect = CGRectMake(Constants.itemWidth/2, 0, limitWidth, self.collectionView.frame.size.height)

            var triggerCenter = moveCenter
            
            if limitRect.contains(locationInView) {
                // 在限制区域范围内
                triggerCenter = moveCenter
            } else {
                // 在限制区域范围外
                var x = locationInView.x
                x = min(x, limitRect.maxX)
                x = max(x, limitRect.minX)
                
                let y = contentHeight / 2.0
                triggerCenter = CGPoint(x: x, y: y)
            }
            
            snapshotView.center = triggerCenter
            self.dragStartPoint = locationInView
            
            let itemWidth = Constants.itemWidth
            if let targetIndexPath = self.collectionView.indexPathForItem(at: triggerCenter),
               let fromIndexPath = self.draggedIndexPath {
                if targetIndexPath != fromIndexPath {

                    
                    if triggerCenter.x > self.endOffsetX - itemWidth {
                        // 右侧容器边缘，滚动到最后一个
                        if !self.isScrolling {
                            self.isScrolling = true

                            print("111111")
                            UIView.animate(withDuration: 0.24, delay: 0, options: .curveLinear) { [weak self] in
                                guard let self = self else { return }

                                let lastIndexPath = IndexPath(row: self.imageModels.count - 1, section: 0)
                                self.swapCell(fromIndexPath, lastIndexPath)
                                
                                self.collectionView.scrollToItem(at: lastIndexPath, at: .centeredHorizontally, animated: false)
                            } completion: { [weak self] _ in
                                guard let self = self else { return }
                                self.isScrolling = false
                                
                                self.resetOffsetX()
                            }
                        }
                    } else if triggerCenter.x < self.startOffsetX + itemWidth {
                        // 左侧容器边缘，滚动到第一个
                        if !self.isScrolling {
                            self.isScrolling = true
                            UIView.animate(withDuration: 0.24, delay: 0, options: .curveLinear) { [weak self] in
                                guard let self = self else { return }
                                
                                let firstIndexPath = IndexPath(row: 0, section: 0)
                                self.swapCell(fromIndexPath, firstIndexPath)
                                
                                self.collectionView.scrollToItem(at: firstIndexPath, at: .centeredHorizontally, animated: false)
                            } completion: { [weak self] _ in
                                guard let self = self else { return }
                                self.isScrolling = false
                                
                                self.resetOffsetX()
                            }
                        }
                    } else {
                        print("333333333333")
                        self.swapCell(fromIndexPath, targetIndexPath)
                    }
                    
                    //                    if triggerCenter.x > visibleWidth - itemWidth / 2 {
                    //                        // 右侧容器边缘，滚动到最后一个
                    //                        if !self.isScrolling {
                    //                            self.isScrolling = true
                    //
                    //                            print("1111111")
                    //                            let offsetX = self.collectionView.contentSize.width - self.collectionView.frame.size.width
                    //                            UIView.animate(withDuration: 0.24, delay: 0, options: .curveEaseOut) { [weak self] in
                    //                                guard let self = self else { return }
                    //                                self.collectionView.setContentOffset(CGPoint(x: offsetX, y: 0), animated: false)
                    //                                self.swapCell(fromIndexPath, targetIndexPath)
                    //                            } completion: { [weak self] _ in
                    //                                guard let self = self else { return }
                    //                                self.isScrolling = false
                    //                            }
                    //                        }
                    //                    } else if triggerCenter.x < self.collectionView.contentOffset.x + itemWidth {
                    //                        // 左侧容器边缘，滚动到第一个
                    //                        if !self.isScrolling {
                    //                            self.isScrolling = true
                    //
                    //                            print("222222222")
                    //                            UIView.animate(withDuration: 0.24, delay: 0, options: .curveEaseOut) { [weak self] in
                    //                                guard let self = self else { return }
                    //                                self.collectionView.setContentOffset(CGPointZero, animated: false)
                    //                                self.swapCell(fromIndexPath, targetIndexPath)
                    //                            } completion: { [weak self] _ in
                    //                                guard let self = self else { return }
                    //                                self.isScrolling = false
                    //                            }
                    //                        }
                    //                    } else {
                    //                        self.swapCell(fromIndexPath, targetIndexPath)
                    //                    }
                }
            }
            break
        case .ended, .cancelled:
            guard let indexPath = self.draggedIndexPath,
                  let cell = self.collectionView.cellForItem(at: indexPath),
                  let snapshot = dragingView else { return }
            
            UIView.animate(withDuration: 0.25, animations: {
                let targetFrame = self.collectionView.convert(cell.frame, to: contentView)
                snapshot.frame = targetFrame
            }, completion: { _ in
                cell.isHidden = false
                snapshot.removeFromSuperview()
                self.dragingView = nil
                self.draggedIndexPath = nil
            })
            break
        default:
            break
        }
    }
    
    private func resetOffsetX() {
        let startOffsetX = self.collectionView.contentOffset.x
        self.startOffsetX = startOffsetX
        let endOffsetX = self.collectionView.contentOffset.x + self.collectionView.frame.size.width
        self.endOffsetX = endOffsetX
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        
        for cell in self.collectionView.visibleCells {
            if let dragCell = cell as? MISQuestionWritingCorrectDragOrderCell {
                dragCell.isUserInteractionEnabled = true
            }
        }
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        
        for cell in self.collectionView.visibleCells {
            if let dragCell = cell as? MISQuestionWritingCorrectDragOrderCell {
                dragCell.isUserInteractionEnabled = false
            }
        }
    }
    
    private func swapCell(_ fromIndexPath: IndexPath, _ targetIndexPath: IndexPath) {
        self.imageModels.swapAt(fromIndexPath.item, targetIndexPath.item)
        self.collectionView.moveItem(at: fromIndexPath, to: targetIndexPath)
        self.draggedIndexPath = targetIndexPath
        
        if let fromCell = self.collectionView.cellForItem(at: fromIndexPath) as? MISQuestionWritingCorrectDragOrderCell {
            fromCell.imageModel = self.imageModels[fromIndexPath.row]
        }
        
        if let targetCell = self.collectionView.cellForItem(at: targetIndexPath) as? MISQuestionWritingCorrectDragOrderCell {
            targetCell.imageModel = self.imageModels[targetIndexPath.row]
        }
        
    }
    
    @objc private func didClickExpand() {
        self.isExpand = !self.isExpand
        
        let width = self.isExpand ? self.bounds.size.width : 0
        let lineWidth = self.isExpand ? 1 : 0
        let lineRightMargin = self.isExpand ? -Constants.rightMargin : 0
        
        self.layoutIfNeeded()
        UIView.animate(withDuration: 0.24, delay: 0, options: .curveEaseIn) {
            self.bgView.mas_updateConstraints { make in
                make?.width.mas_equalTo()(width)
            }
            self.lineView.mas_updateConstraints { make in
                make?.right.mas_equalTo()(lineRightMargin)
                make?.width.mas_equalTo()(lineWidth)
            }
            self.layoutIfNeeded()
        }
        
        self.collectionView.isHidden = !self.isExpand
        self.lineView.isHidden = !self.isExpand
        self.tipLabel.isHidden = !self.isExpand
    }
    
    private func setupUI() {
        
        self.backgroundColor = UIColor.clear
        self.addSubview(self.bgView)
        self.bgView.addSubview(self.collectionView)
        self.bgView.addSubview(self.tipLabel)
        self.bgView.addSubview(self.lineView)
        self.addSubview(self.correctView)
        
        self.bgView.mas_makeConstraints { make in
            make?.top.right().bottom().mas_equalTo()(0)
            make?.width.mas_equalTo()(0)
        }
        self.collectionView.mas_makeConstraints { make in
            make?.top.mas_equalTo()(18)
            make?.left.mas_equalTo()(0)
            make?.right.mas_equalTo()(self.lineView.mas_left)
            make?.bottom.mas_equalTo()(-48)
        }
        self.lineView.mas_makeConstraints { make in
            make?.top.mas_equalTo()(18)
            make?.bottom.mas_equalTo()(-18)
            make?.right.mas_equalTo()(0)
            make?.width.mas_equalTo()(0)
        }
        self.tipLabel.mas_makeConstraints { make in
            make?.left.mas_equalTo()(18)
            make?.bottom.mas_equalTo()(-18)
        }
        self.correctView.mas_makeConstraints { make in
            make?.top.mas_equalTo()(18)
            make?.bottom.mas_equalTo()(-18)
            make?.right.mas_equalTo()(0)
            make?.width.mas_equalTo()(Constants.correntWidth)
        }
    }
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 0, left: 18, bottom: 0, right: 18)
        layout.minimumLineSpacing = Constants.itemSpace
        layout.minimumInteritemSpacing = Constants.itemSpace
        layout.itemSize = CGSize(width: Constants.itemWidth, height: Constants.itemWidth)
        layout.scrollDirection = .horizontal
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
        collectionView.register(MISQuestionWritingCorrectDragOrderCell.self, forCellWithReuseIdentifier: "MISQuestionDragOrderCell")
        collectionView.showsVerticalScrollIndicator = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.isHidden = true
        return collectionView
    }()
    
    private lazy var bgView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.9)
        return view
    }()
    
    private lazy var lineView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        view.isHidden = true
        return view
    }()
    
    private lazy var correctView: MISQuestionWritingCorrectView = {
        let view = MISQuestionWritingCorrectView()
        let tap = UITapGestureRecognizer(target: self, action: #selector(didClickExpand))
        view.isUserInteractionEnabled = true
        view.addGestureRecognizer(tap)
        view.correctButton.addTarget(self, action: #selector(didClickCorrect), for: .touchUpInside)
        return view
    }()
    
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.white.withAlphaComponent(0.7)
        label.text = "长按可拖动调整顺序"
        label.font = UIFont.systemFont(ofSize: 14)
        label.isHidden = true
        return label
    }()
}

extension MISQuestionWritingCorrectDragView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.imageModels.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MISQuestionDragOrderCell", for: indexPath)
        if let imageCell = cell as? MISQuestionWritingCorrectDragOrderCell {
            imageCell.imageModel = self.imageModels[indexPath.row]
            imageCell.onDeleteClickBlock = { [weak self] imageId in
                self?.deleteImageModelWithImageId(imageId)
            }
        }
        return cell
    }
}
