//
//  FeedUIIntegrationTests+LoaderSpy.swift
//  EssentialFeediOSTests
//
//  Created by Alberto Garcia Paul on 15/11/23.
//

import Combine
import EssentialFeed
import EssentialFeediOS

extension FeedUIIntegrationTests {
    
    @MainActor
    class LoaderSpy {
        // MARK: - FeedLoader
        private var feedRequests = [PassthroughSubject<Paginated<FeedImage>, Error>]()
        
        var loadFeedCallCount: Int {
            feedRequests.count
        }
        
        func loadPublisher() -> AnyPublisher<Paginated<FeedImage>, Error> {
            let publlisher = PassthroughSubject<Paginated<FeedImage>, Error>()
            feedRequests.append(publlisher)
            return publlisher.eraseToAnyPublisher()
        }
        
        func completeFeedLoading(with feed: [FeedImage] = [], at index: Int = 0) {
            feedRequests[index].send(Paginated(items: feed, loadMorePublisher: { [weak self]  in
                self?.loadMorePublisher() ?? Empty().eraseToAnyPublisher()
            }))
            feedRequests[index].send(completion: .finished)
        }
        
        func completeFeedLoadingWithError(at index: Int = 0) {
            feedRequests[index].send(completion: .failure(anyNSError()))
        }
        
        // MARK: - LoadMoreFeedLoader
        
        private var loadMoreRequests = [PassthroughSubject<Paginated<FeedImage>, Error>]()
        
        var loadMoreCallCount: Int {
            loadMoreRequests.count
        }
        
        func loadMorePublisher() -> AnyPublisher<Paginated<FeedImage>, Error> {
            let publlisher = PassthroughSubject<Paginated<FeedImage>, Error>()
            loadMoreRequests.append(publlisher)
            return publlisher.eraseToAnyPublisher()
        }
        
        func completeLoadMore(with feed: [FeedImage] = [], lastPage: Bool = false, at index: Int = 0) {
            loadMoreRequests[index].send(Paginated(
                items: feed,
                loadMorePublisher: lastPage ? nil : { [weak self] in
                    self?.loadMorePublisher() ?? Empty().eraseToAnyPublisher()
                }))
        }
        
        func completeLoadMoreWithError(at index: Int = 0) {
            loadMoreRequests[index].send(completion: .failure(anyNSError()))
        }
        
        // MARK: - FeedImageDataLoader

        private var imageRequests = [(
            url: URL,
            publisher: AsyncThrowingStream<Data, Error>,
            continuation: AsyncThrowingStream<Data, Error>.Continuation,
            result: AsyncResult?
        )]()
        
        enum AsyncResult {
            case success
            case failure
            case cancelled
        }
        
        var loadedImageURLs: [URL] {
            return imageRequests.map { $0.url }
        }
        
        private(set) var cancelledImageURLs = [URL]()
        
        private struct NoResponse: Error {}
        private struct Timeout: Error {}
        
        func loadImageData(from url: URL) async throws -> Data {
            let (stream, continuation) = AsyncThrowingStream<Data, Error>.makeStream()
            let index = imageRequests.count
            imageRequests.append((url, stream, continuation, nil))
            
            do {
                for try await result in stream {
                    try Task.checkCancellation()
                    imageRequests[index].result = .success
                    return result
                }
                
                try Task.checkCancellation()
                
                throw NoResponse()
            } catch {
                if Task.isCancelled {
                    cancelledImageURLs.append(url)
                    imageRequests[index].result = .cancelled
                } else {
                    imageRequests[index].result = .failure
                }
                throw error
            }
        }
        
        func completeImageLoading(with imageData: Data = Data(), at index: Int = 0) {
            imageRequests[index].continuation.yield(imageData)
            imageRequests[index].continuation.finish()
            
            while imageRequests[index].result == nil { RunLoop.current.run(until: Date()) }
        }
        
        func completeImageLoadingWithError(at index: Int = 0) {
            imageRequests[index].continuation.finish(throwing: anyNSError())
            
            while imageRequests[index].result == nil { RunLoop.current.run(until: Date()) }
        }
        
        func imageResult(at index: Int, timeout: TimeInterval = 1) async throws -> AsyncResult {
            let maxDate = Date() + timeout

            while Date() <= maxDate {
                if let result = imageRequests[index].result {
                    return result
                }

                await Task.yield()
            }

            throw Timeout()
        }
        
        func cancelPendingRequests() async throws {
            for (index, request) in imageRequests.enumerated() where request.result == nil {
                request.continuation.finish(throwing: CancellationError())
                
                while imageRequests[index].result == nil { await Task.yield() }
            }
        }
    }
}
