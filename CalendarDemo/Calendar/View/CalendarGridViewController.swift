//
//  CalendarGridViewController.swift
//  CalendarDemo
//

import SwiftUI
import UIKit

/// Horizontally paged collection view: one section per month, one full page per section.
final class CalendarGridViewController: UIViewController {
    private let viewModel: CalendarViewModel
    /// The month the collection view is on, or is animating towards.
    private var displayedMonthIndex: Int
    private var laidOutSize: CGSize = .zero

    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout())

    private let cellRegistration: UICollectionView.CellRegistration<UICollectionViewCell, IndexPath>

    init(viewModel: CalendarViewModel) {
        self.viewModel = viewModel
        self.displayedMonthIndex = viewModel.visibleMonthIndex
        // Cells get a position, not a day, because the month may not have loaded yet.
        // The SwiftUI content fills itself in when it does.
        self.cellRegistration = .init { cell, _, indexPath in
            cell.contentConfiguration = UIHostingConfiguration {
                CalendarSlotView(slot: indexPath.item, monthIndex: indexPath.section, viewModel: viewModel)
            }
            .margins(.all, 0)
        }
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        collectionView.backgroundColor = .clear
        collectionView.isPagingEnabled = true
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.scrollsToTop = false
        collectionView.accessibilityIdentifier = "calendar.grid"
        collectionView.dataSource = self
        collectionView.delegate = self
        view = collectionView
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Pages are as wide as the view, so the offset must be restored on first layout and on resize.
        guard collectionView.bounds.size != laidOutSize, !collectionView.bounds.isEmpty else { return }
        laidOutSize = collectionView.bounds.size
        collectionView.layoutIfNeeded()
        scrollToDisplayedMonth(animated: false)
    }

    func showMonth(at index: Int, animated: Bool) {
        guard index != displayedMonthIndex else { return }
        displayedMonthIndex = index
        // Before the first layout there are no pages yet; viewDidLayoutSubviews will scroll.
        guard laidOutSize != .zero else { return }
        scrollToDisplayedMonth(animated: animated)
    }

    private func scrollToDisplayedMonth(animated: Bool) {
        let firstDay = IndexPath(item: 0, section: displayedMonthIndex)
        guard let frame = collectionView.layoutAttributesForItem(at: firstDay)?.frame else { return }
        // Deriving the page from the laid out frame also works right-to-left.
        let width = collectionView.bounds.width
        let page = (frame.midX / width).rounded(.down)
        collectionView.setContentOffset(CGPoint(x: page * width, y: 0), animated: animated)
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let day = NSCollectionLayoutItem(layoutSize: .init(
            widthDimension: .fractionalWidth(1 / CGFloat(CalendarPageLayout.daysPerWeek)),
            heightDimension: .fractionalHeight(1)
        ))
        let week = NSCollectionLayoutGroup.horizontal(
            layoutSize: .init(
                widthDimension: .fractionalWidth(1),
                heightDimension: .fractionalHeight(1 / CGFloat(CalendarPageLayout.weeksPerMonth))
            ),
            repeatingSubitem: day,
            count: CalendarPageLayout.daysPerWeek
        )
        let month = NSCollectionLayoutGroup.vertical(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1)),
            repeatingSubitem: week,
            count: CalendarPageLayout.weeksPerMonth
        )
        let configuration = UICollectionViewCompositionalLayoutConfiguration()
        configuration.scrollDirection = .horizontal
        return UICollectionViewCompositionalLayout(
            section: NSCollectionLayoutSection(group: month),
            configuration: configuration
        )
    }
}

// MARK: - UICollectionViewDataSource

extension CalendarGridViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        viewModel.monthCount
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        CalendarPageLayout.daysPerPage
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        collectionView.dequeueConfiguredReusableCell(
            using: cellRegistration,
            for: indexPath,
            item: indexPath
        )
    }
}

// MARK: - UICollectionViewDelegate

extension CalendarGridViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // The view model owns selection, not the collection view.
        collectionView.deselectItem(at: indexPath, animated: false)
        // Nothing to select until the month has loaded.
        guard let day = viewModel.day(at: indexPath.item, inMonth: indexPath.section) else { return }
        viewModel.select(day.date)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        // Only follow the user's finger; programmatic scrolls already started from the view model.
        guard scrollView.isTracking || scrollView.isDecelerating else { return }
        let center = CGPoint(x: scrollView.bounds.midX, y: scrollView.bounds.midY)
        guard let index = collectionView.indexPathForItem(at: center)?.section,
              index != displayedMonthIndex else { return }
        displayedMonthIndex = index
        viewModel.showMonth(at: index)
    }
}

// MARK: - SwiftUI bridge

struct CalendarGrid: UIViewControllerRepresentable {
    let viewModel: CalendarViewModel
    /// Passed as a value so that a change triggers `updateUIViewController`.
    let visibleMonthIndex: Int

    func makeUIViewController(context: Context) -> CalendarGridViewController {
        CalendarGridViewController(viewModel: viewModel)
    }

    func updateUIViewController(_ controller: CalendarGridViewController, context: Context) {
        controller.showMonth(
            at: visibleMonthIndex,
            animated: !context.environment.accessibilityReduceMotion
        )
    }
}
