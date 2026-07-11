import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { MessageSquare, Star } from 'lucide-react';
import { ownerApi } from '@/features/shared/api';
import { Card, ErrorState, PageHeader } from './components/common';
import { queryKeys } from './queryKeys';

export function ReviewsPage() {
  const workshop = useQuery({ queryKey: queryKeys.workshop, queryFn: ownerApi.workshop });
  const queryClient = useQueryClient();
  const [drafts, setDrafts] = useState<Record<string, string>>({});
  const reviews = useQuery({
    queryKey: ['reviews', workshop.data?.id],
    queryFn: () => ownerApi.reviews(workshop.data!.id),
    enabled: Boolean(workshop.data?.id),
  });
  const reply = useMutation({
    mutationFn: ({ id, content }: { id: string; content: string }) => ownerApi.replyToReview(id, content),
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: ['reviews', workshop.data?.id] }),
  });

  return (
    <div className="page">
      <PageHeader title="Customer reviews" description="Understand customer feedback and respond professionally." />
      {reviews.isLoading ? (
        <Card className="state">Loading customer feedback…</Card>
      ) : reviews.isError ? (
        <ErrorState message="We couldn't load reviews for this workshop." />
      ) : reviews.data?.length ? (
        <div className="review-list">
          {reviews.data.map((review) => (
            <Card key={review.id} className="review">
              <div className="review-head">
                <div>
                  <strong>{review.customerName}</strong>
                  <time>{new Date(review.createdAt).toLocaleDateString()}</time>
                </div>
                <span className="star-row">
                  {Array.from({ length: 5 }, (_, star) => (
                    <Star key={star} size={15} fill={star < review.rating ? 'currentColor' : 'none'} />
                  ))}
                </span>
              </div>
              <p>{review.comment || 'No written feedback was left.'}</p>
              {review.reply ? (
                <div className="owner-reply">
                  <MessageSquare size={15} />
                  <div>
                    <strong>Your reply</strong>
                    <p>{review.reply.content}</p>
                  </div>
                </div>
              ) : (
                <form
                  className="reply-form"
                  onSubmit={(event) => {
                    event.preventDefault();
                    const content = drafts[review.id]?.trim();
                    if (content) reply.mutate({ id: review.id, content });
                  }}
                >
                  <input
                    value={drafts[review.id] ?? ''}
                    onChange={(event) => setDrafts({ ...drafts, [review.id]: event.target.value })}
                    placeholder="Write a thoughtful reply…"
                    maxLength={1000}
                  />
                  <button className="secondary-button" disabled={reply.isPending}>
                    Reply
                  </button>
                </form>
              )}
            </Card>
          ))}
        </div>
      ) : (
        <Card className="state">
          <strong>No reviews yet</strong>
          <p>Customer reviews will appear here after completed services.</p>
        </Card>
      )}
    </div>
  );
}
